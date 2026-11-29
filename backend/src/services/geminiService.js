const path = require('path');
const dotenv = require('dotenv');
const config = require('../config');
const {
  mockLabs,
  mockServicePackages,
  mockCommunityPosts,
  mockEvents,
  mockOrders,
  mockUsers,
} = require('../data/mockStore');

const DEFAULT_SUGGESTIONS = [
  'Gợi ý loại film chụp chân dung ban đêm ít hạt?',
  'Lab nào tráng C-41 hoặc ECN-2 uy tín ở Hà Nội?',
  'Người mới chơi máy film cơ nên bắt đầu từ đâu?',
  'Có sự kiện Photowalk hay Workshop nào sắp diễn ra không?',
];

function stripVietnameseTones(input = '') {
  return String(input || '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'D')
    .toLowerCase();
}

function tokenize(text = '') {
  return stripVietnameseTones(text)
    .split(/[^a-z0-9]+/)
    .filter((w) => w.length >= 2);
}

const DEPRECATED_GEMINI_MODELS = new Set([
  'gemini-1.5-flash',
  'gemini-1.5-pro',
  'gemini-2.0-flash',
  'gemini-2.0-flash-lite',
  'gemini-2.5-flash',
  'gemini-2.5-pro',
]);

const ACTIVE_FALLBACK_MODELS = [
  'gemini-3.5-flash-lite',
  'gemini-3.5-flash',
  'gemini-3.6-flash',
  'gemini-3.8-flash',
  'gemini-3.7-flash',
];

function getRuntimeGeminiConfig() {
  let apiKey = (process.env.GEMINI_API_KEY || config.GEMINI?.apiKey || '').trim();
  let model = (process.env.GEMINI_MODEL || config.GEMINI?.model || 'gemini-3.5-flash').trim();

  try {
    const envPath = path.resolve(__dirname, '../../.env');
    const parsed = dotenv.config({ path: envPath, override: false }).parsed || {};
    if (!apiKey && parsed.GEMINI_API_KEY) {
      apiKey = String(parsed.GEMINI_API_KEY).trim();
      process.env.GEMINI_API_KEY = apiKey;
    }
    if (parsed.GEMINI_MODEL) {
      model = String(parsed.GEMINI_MODEL).trim();
    }
  } catch (_) {}

  if (!model || DEPRECATED_GEMINI_MODELS.has(model.toLowerCase())) {
    model = ACTIVE_FALLBACK_MODELS[0];
  }

  return { apiKey, model };
}

function scoreTextMatch(tokens, text = '') {
  if (!tokens.length || !text) return 0;
  const hay = stripVietnameseTones(text);
  let score = 0;
  for (const tk of tokens) {
    if (hay.includes(tk)) score += 2;
  }
  return score;
}

function retrieveRagContext(query, user = {}) {
  const tokens = tokenize(query);
  const normQuery = stripVietnameseTones(query);

  // 1. User personalization snapshot from recent orders
  const userOrders = mockOrders.filter(
    (o) =>
      user &&
      (o.customer_id === user.user_id ||
        (user.db_user_id && Number(o.db_customer_id) === Number(user.db_user_id)))
  );
  const recentOrderSummaries = userOrders.slice(0, 4).map((o) => {
    const films = Array.isArray(o.items)
      ? o.items.map((it) => `${it.film_name || it.film_type || 'Film'} (${it.process || 'C-41'})`).join(', ')
      : '';
    return `Đơn ${o.order_id} tại ${o.lab_name || 'Lab'}: ${films || 'Tráng & scan'} (${o.status})`;
  });

  // 2. Active Community & Expert Articles (exclude HIDDEN, REPORTED, and locked authors)
  const visiblePosts = mockCommunityPosts.filter((p) => {
    if (p.status === 'HIDDEN' || p.status === 'REPORTED') return false;
    const author = mockUsers.find(
      (u) =>
        u.user_id === p.author_id ||
        String(u.db_user_id) === String(p.author_id) ||
        `usr-${u.db_user_id}` === p.author_id
    );
    return !(author && author.status === 'LOCKED');
  });

  const scoredPosts = visiblePosts
    .map((post) => {
      const base =
        scoreTextMatch(tokens, `${post.title} ${post.category} ${post.content} ${post.author_name}`) +
        (String(post.author_badge || '').toLowerCase().includes('chuyên gia') ? 1 : 0);
      return { post, score: base };
    })
    .sort((a, b) => b.score - a.score);

  const matchedPosts = scoredPosts
    .filter((x) => x.score > 1)
    .slice(0, 3)
    .map((x) => x.post);

  const topPostsForPrompt =
    matchedPosts.length > 0 ? matchedPosts : visiblePosts.slice(0, 3);

  // 3. Approved Film Labs & Packages
  const activeLabs = mockLabs.filter((l) => !l.approval_status || l.approval_status === 'APPROVED');
  const wantsLab =
    /(lab|tiem|trang|scan|gia|ha noi|sai gon|hcm|da nang|c-?41|ecn-?2|bw|den trang|slide|e-?6|nhanh|gan)/.test(
      normQuery
    );

  const scoredLabs = activeLabs
    .map((lab) => {
      const labPkgs = mockServicePackages.filter(
        (sp) => sp.lab_id === lab.lab_id || String(sp.db_lab_id) === String(lab.db_lab_id)
      );
      const pkgText = labPkgs.map((p) => `${p.name} ${p.process_type || ''} ${p.price || ''}`).join(' ');
      const haystack = `${lab.name || lab.lab_name || ''} ${lab.location || lab.address || ''} ${lab.province || ''} ${lab.district || ''} ${(lab.supported_processes || lab.processes || []).join(' ')} ${lab.description || ''} ${pkgText}`;
      let score = scoreTextMatch(tokens, haystack);
      if (user.address && lab.location && scoreTextMatch(tokenize(user.address), lab.location) > 0) {
        score += 1;
      }
      score += Number(lab.rating || lab.avg_rating || 0) * 0.25;
      return { lab, labPkgs, score };
    })
    .sort((a, b) => b.score - a.score);

  const topLabs = scoredLabs.slice(0, wantsLab ? 3 : 2);

  // 4. Photowalk & Workshop Events
  const wantsEvent = /(photowalk|workshop|su kien|giao luu|offline|dao pho|phong toi)/.test(normQuery);
  const scoredEvents = mockEvents
    .map((ev) => ({
      ev,
      score: scoreTextMatch(tokens, `${ev.title} ${ev.type} ${ev.location} ${ev.description}`),
    }))
    .sort((a, b) => b.score - a.score);
  const topEvents = wantsEvent
    ? scoredEvents.slice(0, 3).map((x) => x.ev)
    : scoredEvents.filter((x) => x.score > 1).slice(0, 2).map((x) => x.ev);

  return {
    userProfile: {
      name: user.full_name || 'Nhiếp ảnh gia',
      address: user.address || '',
      recentOrders: recentOrderSummaries,
    },
    posts: topPostsForPrompt,
    referencedPosts: matchedPosts.length > 0 ? matchedPosts : topPostsForPrompt.slice(0, 2),
    labs: topLabs,
    referencedLabs: wantsLab ? topLabs : topLabs.filter((x) => x.score >= 2).slice(0, 2),
    events: topEvents,
  };
}

function buildRagPromptContext(ctx) {
  const lines = [];

  lines.push(`=== HỒ SƠ NGƯỜI DÙNG HIỆN TẠI ===`);
  lines.push(`- Tên: ${ctx.userProfile.name}`);
  if (ctx.userProfile.address) {
    lines.push(`- Khu vực: ${ctx.userProfile.address}`);
  }
  if (ctx.userProfile.recentOrders.length > 0) {
    lines.push(`- Lịch sử đơn gần đây: ${ctx.userProfile.recentOrders.join(' | ')}`);
  }

  lines.push(`\n=== DANH SÁCH FILM LAB ĐANG HOẠT ĐỘNG TRÊN MINILAB ===`);
  if (ctx.labs.length === 0) {
    lines.push('(Chưa có dữ liệu Lab)');
  } else {
    ctx.labs.forEach(({ lab, labPkgs }) => {
      const name = lab.name || lab.lab_name || 'Film Lab';
      const loc = lab.location || lab.address || 'Việt Nam';
      const rating = lab.rating || lab.avg_rating || 4.8;
      const turnaround = lab.turnaround_hours ? `${lab.turnaround_hours} giờ` : '24-48 giờ';
      const processes = Array.isArray(lab.supported_processes || lab.processes)
        ? (lab.supported_processes || lab.processes).join(', ')
        : 'C-41, B&W';
      const pkgs = labPkgs
        .slice(0, 4)
        .map((p) => `${p.name}: ${Number(p.price || 0).toLocaleString('vi-VN')}đ`)
        .join('; ');
      lines.push(
        `- [${lab.lab_id}] ${name} | Khu vực: ${loc} | Đánh giá: ${rating}/5 | Trả file: ${turnaround} | Quy trình: ${processes}${pkgs ? ` | Gói dịch vụ: ${pkgs}` : ''}`
      );
    });
  }

  lines.push(`\n=== KHO BÀI VIẾT CHUYÊN GIA & CỘNG ĐỒNG MINILAB ===`);
  if (ctx.posts.length === 0) {
    lines.push('(Chưa có bài viết)');
  } else {
    ctx.posts.forEach((p) => {
      const snippet = String(p.content || '').replace(/\s+/g, ' ').slice(0, 320);
      lines.push(
        `- [${p.post_id}] "${p.title}" (Tác giả: ${p.author_name || 'Chuyên gia'} - ${p.category || 'Kỹ thuật'}): ${snippet}`
      );
    });
  }

  if (ctx.events.length > 0) {
    lines.push(`\n=== SỰ KIỆN PHOTOWALK & WORKSHOP SẮP DIỄN RA ===`);
    ctx.events.forEach((ev) => {
      const count = Array.isArray(ev.registrations)
        ? ev.registrations.filter((r) => !r.status || r.status === 'REGISTERED' || r.status === 'ATTENDED').length
        : Number(ev.registered_count || ev.current_participants || 0);
      const maxSlots = Number(ev.max_participants || ev.max_slots || 20);
      lines.push(
        `- [${ev.event_id}] ${ev.title} (${ev.type}) | Host: ${ev.host_name} | Ngày: ${String(ev.date || '').split('T')[0]} | Địa điểm: ${ev.location} | Đã đăng ký: ${count}/${maxSlots} | Phí: ${Number(ev.fee || 0) === 0 ? 'Miễn phí' : `${Number(ev.fee).toLocaleString('vi-VN')}đ`}`
      );
    });
  }

  return lines.join('\n');
}

function buildReferencedPayload(ctx) {
  const referencedLabs = (ctx.referencedLabs || []).map(({ lab }) => ({
    lab_id: lab.lab_id,
    name: lab.name || lab.lab_name || 'Film Lab',
    location: lab.location || lab.address || '',
    rating: Number(lab.rating || lab.avg_rating || 4.8),
    price_range: lab.price_range || '',
    turnaround_hours: Number(lab.turnaround_hours || 24),
  }));

  const referencedPosts = (ctx.referencedPosts || []).map((p) => ({
    post_id: p.post_id,
    title: p.title,
    author_name: p.author_name || 'Chuyên gia nhiếp ảnh',
    category: p.category || 'Kỹ thuật chụp',
    likes_count: Number(p.likes_count || 0),
    comments_count: Number(p.comments_count || 0),
  }));

  const referencedEvents = (ctx.events || []).map((ev) => {
    const count = Array.isArray(ev.registrations)
      ? ev.registrations.filter((r) => !r.status || r.status === 'REGISTERED' || r.status === 'ATTENDED').length
      : Number(ev.registered_count || ev.current_participants || 0);
    return {
      event_id: ev.event_id,
      title: ev.title,
      type: ev.type || 'PHOTOWALK',
      date: String(ev.date || '').split('T')[0],
      location: ev.location || '',
      registered_count: count,
      max_slots: Number(ev.max_participants || ev.max_slots || 20),
    };
  });

  return { referencedLabs, referencedPosts, referencedEvents };
}

function buildLocalFallbackReply(query, ctx, reasonNote) {
  const parts = [];
  parts.push(`Hiện tại kết nối Gemini AI chưa sẵn sàng (${reasonNote}), nhưng mình đã tìm nhanh thông tin liên quan trong dữ liệu MiniLab cho câu hỏi "${query}":`);

  if (ctx.referencedLabs.length > 0) {
    parts.push('\nFilm Lab phù hợp:');
    ctx.referencedLabs.forEach(({ lab }) => {
      parts.push(`• ${lab.name || lab.lab_name} (${lab.location || lab.address || 'Việt Nam'}) — Đánh giá ${lab.rating || lab.avg_rating || 4.8}/5`);
    });
  }
  if (ctx.referencedPosts.length > 0) {
    parts.push('\nBài viết chuyên gia tham khảo:');
    ctx.referencedPosts.forEach((p) => {
      parts.push(`• ${p.title} (${p.author_name || 'Cộng đồng'})`);
    });
  }
  if (ctx.events.length > 0) {
    parts.push('\nSự kiện Photowalk/Workshop:');
    ctx.events.forEach((ev) => {
      parts.push(`• ${ev.title} — ${ev.location}`);
    });
  }
  return parts.join('\n');
}

async function callGeminiRest({ apiKey, model, systemInstruction, contents }) {
  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent?key=${encodeURIComponent(apiKey)}`;
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 25000);

  try {
    const response = await fetch(endpoint, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      signal: controller.signal,
      body: JSON.stringify({
        system_instruction: {
          parts: [{ text: systemInstruction }],
        },
        contents,
        generationConfig: {
          temperature: 0.65,
          maxOutputTokens: 2048,
        },
      }),
    });

    const json = await response.json().catch(() => ({}));
    if (!response.ok) {
      const errMsg = json?.error?.message || `HTTP ${response.status}`;
      const err = new Error(errMsg);
      err.status = response.status;
      throw err;
    }

    const parts = json?.candidates?.[0]?.content?.parts || [];
    const text = parts
      .filter((p) => !p.thought && typeof p.text === 'string')
      .map((p) => p.text)
      .join('\n')
      .trim();

    if (!text) {
      throw new Error('Gemini trả về nội dung trống.');
    }

    return text;
  } finally {
    clearTimeout(timeout);
  }
}

async function generatePhotographyAnswer({ message, history = [], user = {} }) {
  const cleanMessage = String(message || '').trim();
  const ctx = retrieveRagContext(cleanMessage, user);
  const refs = buildReferencedPayload(ctx);
  const { apiKey, model } = getRuntimeGeminiConfig();

  if (!apiKey) {
    return {
      reply: buildLocalFallbackReply(
        cleanMessage,
        ctx,
        'chưa cấu hình GEMINI_API_KEY trong backend/.env'
      ),
      model,
      mode: 'LOCAL_RAG_FALLBACK',
      configured: false,
      referenced_labs: refs.referencedLabs,
      referenced_posts: refs.referencedPosts,
      referenced_events: refs.referencedEvents,
      suggested_questions: DEFAULT_SUGGESTIONS,
    };
  }

  const ragContextText = buildRagPromptContext(ctx);
  const systemInstruction = [
    'Bạn là Trợ lý AI Nhiếp ảnh Phim (Analog) chính thức của nền tảng MiniLab tại Việt Nam.',
    'Nhiệm vụ của bạn:',
    '1. Giải đáp chính xác, dễ hiểu bằng tiếng Việt về nhiếp ảnh phim: chọn cuộn film (Kodak Portra, Gold, ColorPlus, Fujifilm, Ilford HP5, CineStill, Vision3...), ISO, đo sáng (Sunny 16), push/pull, quy trình tráng C-41 / ECN-2 / B&W / E-6, máy ảnh cơ và ống kính.',
    '2. Ưu tiên sử dụng DỮ LIỆU THẬT từ hệ thống MiniLab bên dưới (Film Lab, bảng giá, bài viết chuyên gia, sự kiện Photowalk và lịch sử đơn của người dùng) để gợi ý sát thực tế. Tuyệt đối KHÔNG tự bịa tên Lab, giá tiền hay bài viết không có trong dữ liệu.',
    '3. Trả lời súc tích, thân thiện, có gạch đầu dòng rõ ràng, dễ đọc trên màn hình điện thoại (không viết quá dài dòng).',
    '',
    ragContextText,
  ].join('\n');

  const safeHistory = Array.isArray(history) ? history.slice(-8) : [];
  const contents = [];
  for (const turn of safeHistory) {
    const text = String(turn?.text || turn?.content || '').trim();
    if (!text) continue;
    const role = turn?.role === 'model' || turn?.role === 'assistant' ? 'model' : 'user';
    contents.push({ role, parts: [{ text }] });
  }
  contents.push({ role: 'user', parts: [{ text: cleanMessage }] });

  const candidateModels = Array.from(new Set([model, ...ACTIVE_FALLBACK_MODELS]))
    .filter((m) => m && !DEPRECATED_GEMINI_MODELS.has(String(m).toLowerCase()));
  let lastError = null;

  for (const candidate of candidateModels) {
    try {
      const reply = await callGeminiRest({
        apiKey,
        model: candidate,
        systemInstruction,
        contents,
      });
      return {
        reply,
        model: candidate,
        mode: 'GEMINI_RAG',
        configured: true,
        referenced_labs: refs.referencedLabs,
        referenced_posts: refs.referencedPosts,
        referenced_events: refs.referencedEvents,
        suggested_questions: DEFAULT_SUGGESTIONS,
      };
    } catch (err) {
      lastError = err;
      const isRetryable =
        err.status === 404 ||
        err.status === 429 ||
        err.status === 500 ||
        err.status === 502 ||
        err.status === 503 ||
        err.name === 'AbortError';
      if (!isRetryable) {
        break;
      }
    }
  }

  const errNote =
    lastError?.status === 429
      ? 'Gemini API tạm hết hạn mức (429), vui lòng thử lại sau giây lát'
      : lastError?.status === 400 || lastError?.status === 401 || lastError?.status === 403
        ? 'GEMINI_API_KEY không hợp lệ hoặc bị hạn chế quyền'
        : lastError?.message || 'lỗi kết nối Gemini API';

  return {
    reply: buildLocalFallbackReply(cleanMessage, ctx, errNote),
    model,
    mode: 'LOCAL_RAG_FALLBACK',
    configured: true,
    error: errNote,
    referenced_labs: refs.referencedLabs,
    referenced_posts: refs.referencedPosts,
    referenced_events: refs.referencedEvents,
    suggested_questions: DEFAULT_SUGGESTIONS,
  };
}

module.exports = {
  DEFAULT_SUGGESTIONS,
  getRuntimeGeminiConfig,
  generatePhotographyAnswer,
};
