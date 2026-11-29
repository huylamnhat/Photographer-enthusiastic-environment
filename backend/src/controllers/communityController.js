const { mockUsers, mockCommunityPosts, mockEvents, mockAuditLogs } = require('../data/mockStore');
const { runQuery } = require('../config/db');

function enrichPostWithAuthor(post, currentUserId = '') {
  if (!post) return post;
  const author = mockUsers.find(u => 
    u.user_id === post.author_id || 
    String(u.db_user_id) === String(post.author_id) || 
    `usr-${u.db_user_id}` === post.author_id
  );
  const isLiked = Boolean(currentUserId && Array.isArray(post.liked_user_ids) && post.liked_user_ids.includes(currentUserId));
  const safeComments = Array.isArray(post.comments) ? post.comments : [];
  if (!author) {
    return {
      ...post,
      is_liked: isLiked,
      comments: safeComments,
      comments_count: safeComments.length,
    };
  }

  const isLocked = author.status === 'LOCKED';
  return {
    ...post,
    is_liked: isLiked,
    comments: safeComments,
    comments_count: safeComments.length,
    author_name: isLocked ? 'Người dùng vi phạm' : author.full_name,
    author_avatar: isLocked
      ? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150'
      : (author.avatar_url || post.author_avatar),
    author_badge: isLocked
      ? 'NGƯỜI DÙNG VI PHẠM'
      : (author.role === 'Expert' ? 'Chuyên gia nhiếp ảnh' : 'Thành viên cộng đồng'),
    author_status: author.status,
    is_author_locked: isLocked,
  };
}

exports.getAllPosts = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const { category, search } = req.query;
  const currentUserId = req.user?.user_id || '';
  // Bỏ các bài bị ẩn thủ công (HIDDEN)
  let posts = mockCommunityPosts.filter(p => p.status !== 'HIDDEN');

  // Tạm thời ẩn các bài viết của những tác giả đang bị ban (LOCKED) trên bảng tin cộng đồng
  posts = posts.filter(p => {
    const author = mockUsers.find(u => 
      u.user_id === p.author_id || 
      String(u.db_user_id) === String(p.author_id) || 
      `usr-${u.db_user_id}` === p.author_id
    );
    if (author && author.status === 'LOCKED') {
      return false;
    }
    return true;
  });

  if (category && category !== 'Tất cả') {
    posts = posts.filter(p => p.category.toLowerCase().includes(category.toLowerCase()));
  }

  if (search) {
    const q = search.toLowerCase();
    posts = posts.filter(p => p.title.toLowerCase().includes(q) || p.content.toLowerCase().includes(q));
  }

  const enrichedPosts = posts.map(p => enrichPostWithAuthor(p, currentUserId));

  return res.json({
    success: true,
    count: enrichedPosts.length,
    data: enrichedPosts
  });
};

exports.getPostById = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const { id } = req.params;
  const currentUserId = req.user?.user_id || '';
  const post = mockCommunityPosts.find(p => p.post_id === id);
  if (!post) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy bài viết' });
  }

  const author = mockUsers.find(u => 
    u.user_id === post.author_id || 
    String(u.db_user_id) === String(post.author_id) || 
    `usr-${u.db_user_id}` === post.author_id
  );
  if (author && author.status === 'LOCKED' && (!req.user || req.user.role !== 'Admin')) {
    return res.status(403).json({
      success: false,
      message: 'Bài viết này tạm thời bị ẩn do tài khoản tác giả đang bị khóa (ban) vi phạm quy định cộng đồng.'
    });
  }

  return res.json({
    success: true,
    data: enrichPostWithAuthor(post, currentUserId)
  });
};

exports.createPost = async (req, res) => {
  const user = req.user || {};
  const { title, content, category, image_url } = req.body;

  if (!title || !content) {
    return res.status(400).json({ success: false, message: 'Vui lòng điền tiêu đề và nội dung bài viết' });
  }

  const now = new Date();
  const newPost = {
    post_id: `post-${Date.now().toString().slice(-5)}`,
    author_id: user.user_id || 'usr-001',
    author_name: user.full_name || 'Nguyễn Hoàng Anh',
    author_avatar: user.avatar_url || 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
    author_badge: user.role === 'Expert' ? 'Chuyên gia nhiếp ảnh' : 'Thành viên cộng đồng',
    title,
    content,
    category: category || 'Kỹ thuật chụp',
    image_url: image_url || 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=800',
    likes_count: 1,
    comments_count: 0,
    status: 'ACTIVE',
    needs_audit: true,
    moderated_by: null,
    moderated_at: null,
    report_count: 0,
    created_at: now.toISOString(),
    comments: []
  };

  mockCommunityPosts.unshift(newPost);

  // Persist new Community Post directly to SQL Server (FilmLabPlatform)
  const safePostCode = newPost.post_id.replace(/'/g, "''");
  const safeTitle = String(newPost.title || '').replace(/'/g, "''");
  const safeContent = String(newPost.content || '').replace(/'/g, "''");
  const safeCover = String(newPost.image_url || '').replace(/'/g, "''");
  const dbAuthorId = Number(user.db_user_id) || 5;
  await runQuery(`
    INSERT INTO Post_Article (post_code, author_id, post_category_id, post_type, title, slug, content, cover_image_url, likes_count, comments_count, report_count, status, moderated_by, published_at, created_at)
    VALUES ('${safePostCode}', ${dbAuthorId}, 1, 'ARTICLE', N'${safeTitle}', 'post-${Date.now()}', N'${safeContent}', '${safeCover}', 0, 0, 0, 'ACTIVE', NULL, SYSUTCDATETIME(), SYSUTCDATETIME());
  `).catch(() => {});

  mockAuditLogs.unshift({
    id: `LOG-${Date.now().toString().slice(-5)}`,
    timestamp: now.toISOString().replace('T', ' ').slice(0, 19),
    actor: `${newPost.author_name} (CUSTOMER)`,
    action: 'CREATE_POST',
    entity: `Post_Article #${newPost.post_id}`,
    entity_name: 'Post_Article',
    entity_id: newPost.post_id,
    ip: req.ip || '127.0.0.1',
    oldVal: '{}',
    newVal: JSON.stringify({ title: newPost.title, category: newPost.category, status: 'ACTIVE', needs_audit: true })
  });

  return res.status(201).json({
    success: true,
    message: 'Đăng bài viết thành công',
    data: newPost
  });
};

exports.reportPost = (req, res) => {
  const { id } = req.params;
  const { reason } = req.body;
  const post = mockCommunityPosts.find(p => p.post_id === id);

  if (!post) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy bài viết' });
  }

  post.status = 'REPORTED';
  post.report_count = (post.report_count || 0) + 1;
  post.report_reason = reason || 'Báo cáo vi phạm nội dung / spam từ người dùng Mobile';

  const safeRepCode = String(post.post_id || '').replace(/'/g, "''");
  const safeRepReason = String(post.report_reason || '').replace(/'/g, "''");
  runQuery(`
    UPDATE Post_Article
    SET status = 'REPORTED',
        report_count = ${Number(post.report_count) || 1},
        report_reason = N'${safeRepReason}'
    WHERE post_code = '${safeRepCode}';
  `).catch(() => {});

  const now = new Date();
  mockAuditLogs.unshift({
    id: `LOG-${Date.now().toString().slice(-5)}`,
    timestamp: now.toISOString().replace('T', ' ').slice(0, 19),
    actor: `${req.user?.full_name || 'Thành viên'} (CUSTOMER)`,
    action: 'REPORT_POST',
    entity: `Post_Article #${post.post_id}`,
    entity_name: 'Post_Article',
    entity_id: post.post_id,
    ip: req.ip || '127.0.0.1',
    oldVal: '{"status":"ACTIVE"}',
    newVal: JSON.stringify({ status: 'REPORTED', reason: post.report_reason })
  });

  return res.json({
    success: true,
    message: 'Đã gửi báo cáo bài viết tới Admin kiểm duyệt!',
    data: post
  });
};

exports.addComment = async (req, res) => {
  const { id } = req.params;
  const { content } = req.body;
  const user = req.user || {};

  const post = mockCommunityPosts.find(p => p.post_id === id);
  if (!post) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy bài viết' });
  }

  const cleanContent = String(content || '').trim();
  if (!cleanContent) {
    return res.status(400).json({ success: false, message: 'Vui lòng nhập nội dung bình luận' });
  }

  const commentCode = `cmt-${Date.now()}`;
  const nowIso = new Date().toISOString();
  const newCmt = {
    comment_id: commentCode,
    user_id: user.user_id || '',
    user_name: user.full_name || 'Khách hàng MiniLab',
    avatar_url: user.avatar_url || 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
    content: cleanContent,
    created_at: nowIso
  };

  if (!Array.isArray(post.comments)) post.comments = [];
  post.comments.push(newCmt);
  post.comments_count = post.comments.length;

  const esc = (v) => String(v || '').replace(/'/g, "''");
  const safePostCode = esc(post.post_id);
  const safeUserCode = esc(user.user_id || '');
  const dbUserId = Number(user.db_user_id) || 0;
  await runQuery(`
    DECLARE @targetPostId BIGINT = (SELECT TOP 1 post_id FROM Post_Article WHERE post_code = '${safePostCode}');
    DECLARE @targetUserId INT = ${dbUserId > 0 ? dbUserId : `(SELECT TOP 1 user_id FROM Users WHERE user_code = '${safeUserCode}')`};
    IF @targetPostId IS NOT NULL AND @targetUserId IS NOT NULL
    BEGIN
      INSERT INTO Post_Comment (comment_code, post_id, user_id, content, status)
      VALUES ('${esc(commentCode)}', @targetPostId, @targetUserId, N'${esc(cleanContent)}', 'VISIBLE');
      UPDATE Post_Article
      SET comments_count = ${Number(post.comments_count)}
      WHERE post_id = @targetPostId;
    END
  `).catch(() => {});

  return res.json({
    success: true,
    message: 'Bình luận thành công',
    data: newCmt,
    comments_count: post.comments_count,
    comments: post.comments
  });
};

exports.toggleLike = async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.user_id || 'anon';
  const post = mockCommunityPosts.find(p => p.post_id === id);
  if (!post) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy bài viết' });
  }

  if (!Array.isArray(post.liked_user_ids)) post.liked_user_ids = [];
  const alreadyLiked = post.liked_user_ids.includes(userId);

  if (alreadyLiked) {
    post.liked_user_ids = post.liked_user_ids.filter(u => u !== userId);
    post.likes_count = Math.max(0, Number(post.likes_count || 1) - 1);
  } else {
    post.liked_user_ids.push(userId);
    post.likes_count = Number(post.likes_count || 0) + 1;
  }
  const isLikedNow = !alreadyLiked;

  const esc = (v) => String(v || '').replace(/'/g, "''");
  const safePostCode = esc(post.post_id);
  const safeUserCode = esc(userId);
  await runQuery(`
    IF OBJECT_ID('dbo.Post_Like', 'U') IS NULL
    BEGIN
      CREATE TABLE dbo.Post_Like (
        post_code VARCHAR(40) NOT NULL,
        user_code VARCHAR(40) NOT NULL,
        created_at DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_Post_Like PRIMARY KEY (post_code, user_code)
      );
    END
    ${isLikedNow
      ? `IF NOT EXISTS (SELECT 1 FROM dbo.Post_Like WHERE post_code = '${safePostCode}' AND user_code = '${safeUserCode}')
           INSERT INTO dbo.Post_Like (post_code, user_code) VALUES ('${safePostCode}', '${safeUserCode}');`
      : `DELETE FROM dbo.Post_Like WHERE post_code = '${safePostCode}' AND user_code = '${safeUserCode}';`}
    UPDATE Post_Article SET likes_count = ${Number(post.likes_count)} WHERE post_code = '${safePostCode}';
  `).catch(() => {});

  return res.json({
    success: true,
    is_liked: isLikedNow,
    likes_count: post.likes_count
  });
};

// Events & Photowalks Helpers
function matchesUserRecord(target = {}, user = {}) {
  if (!user) return false;
  if (target.user_id && user.user_id && String(target.user_id) === String(user.user_id)) {
    return true;
  }
  if (
    target.db_user_id &&
    user.db_user_id &&
    Number(target.db_user_id) > 0 &&
    Number(target.db_user_id) === Number(user.db_user_id)
  ) {
    return true;
  }
  if (
    target.email &&
    user.email &&
    String(target.email).toLowerCase() === String(user.email).toLowerCase()
  ) {
    return true;
  }
  return false;
}

function isEventHost(event, user) {
  if (!event || !user) return false;
  if (event.host_id && user.user_id && String(event.host_id) === String(user.user_id)) {
    return true;
  }
  if (
    event.host_db_id &&
    user.db_user_id &&
    Number(event.host_db_id) > 0 &&
    Number(event.host_db_id) === Number(user.db_user_id)
  ) {
    return true;
  }
  if (
    event.host_email &&
    user.email &&
    String(event.host_email).toLowerCase() === String(user.email).toLowerCase()
  ) {
    return true;
  }
  return false;
}

function getActiveEventRegistrations(event) {
  if (!event || !Array.isArray(event.registrations)) return [];
  return event.registrations.filter(
    r => !r.status || r.status === 'REGISTERED' || r.status === 'ATTENDED'
  );
}

function enrichEventForUser(event, user) {
  const activeRegs = getActiveEventRegistrations(event);
  const count = activeRegs.length;
  const maxSlots = Number(event.max_participants || event.max_slots || 20);
  const hostFlag = isEventHost(event, user);
  const isAdmin = String(user?.role || '').toUpperCase() === 'ADMIN';
  const registeredFlag = !hostFlag && activeRegs.some(r => matchesUserRecord(r, user));

  event.registered_count = count;
  event.current_participants = count;

  return {
    ...event,
    max_participants: maxSlots,
    max_slots: maxSlots,
    registered_count: count,
    current_participants: count,
    remaining_slots: Math.max(0, maxSlots - count),
    is_host: hostFlag,
    is_registered: registeredFlag,
    can_view_registrations: hostFlag || isAdmin,
    registrations: (hostFlag || isAdmin) ? activeRegs : [],
  };
}

// Events & Workshops
exports.getAllEvents = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const user = req.user || {};
  const data = mockEvents.map(ev => enrichEventForUser(ev, user));
  return res.json({
    success: true,
    count: data.length,
    data
  });
};

exports.getEventById = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const { id } = req.params;
  const user = req.user || {};
  const event = mockEvents.find(e => e.event_id === id || String(e.db_event_id) === String(id));
  if (!event) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy sự kiện' });
  }
  return res.json({
    success: true,
    data: enrichEventForUser(event, user)
  });
};

exports.getEventRegistrations = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const { id } = req.params;
  const user = req.user || {};
  const event = mockEvents.find(e => e.event_id === id || String(e.db_event_id) === String(id));
  if (!event) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy sự kiện' });
  }

  const hostFlag = isEventHost(event, user);
  const isAdmin = String(user.role || '').toUpperCase() === 'ADMIN';
  if (!hostFlag && !isAdmin) {
    return res.status(403).json({
      success: false,
      message: 'Chỉ người tổ chức (Host) sự kiện mới có quyền xem danh sách người đăng ký.'
    });
  }

  const activeRegs = getActiveEventRegistrations(event);
  return res.json({
    success: true,
    event_id: event.event_id,
    title: event.title,
    registered_count: activeRegs.length,
    max_participants: Number(event.max_participants || event.max_slots || 20),
    data: activeRegs
  });
};

exports.createEvent = async (req, res) => {
  const user = req.user || {};
  const {
    title,
    type,
    description,
    location,
    venue,
    date,
    start_at,
    max_participants,
    capacity,
    fee,
    cover_image
  } = req.body || {};

  const cleanTitle = String(title || '').trim();
  const cleanLocation = String(location || venue || '').trim();
  if (!cleanTitle || !cleanLocation) {
    return res.status(400).json({
      success: false,
      message: 'Vui lòng nhập đầy đủ tiêu đề và địa điểm tổ chức.'
    });
  }

  const normalizedType = String(type || 'PHOTOWALK').toUpperCase() === 'WORKSHOP' ? 'WORKSHOP' : 'PHOTOWALK';
  const maxSlots = Math.max(2, Math.min(500, Number(max_participants || capacity || 20) || 20));
  const numericFee = Math.max(0, Number(fee || 0) || 0);
  const startDate = new Date(date || start_at || Date.now() + 7 * 24 * 3600 * 1000);
  const validStart = isNaN(startDate.getTime()) ? new Date(Date.now() + 7 * 24 * 3600 * 1000) : startDate;
  const endDate = new Date(validStart.getTime() + 4 * 3600 * 1000);

  const eventCode = `evt-${Date.now().toString().slice(-5)}`;
  const newEvent = {
    event_id: eventCode,
    db_event_id: 0,
    host_id: user.user_id || 'usr-001',
    host_db_id: Number(user.db_user_id) || 0,
    host_name: user.full_name || 'Thành viên MiniLab',
    host_email: user.email || '',
    host_avatar: user.avatar_url || 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=150',
    title: cleanTitle,
    type: normalizedType,
    date: validStart.toISOString(),
    end_date: endDate.toISOString(),
    location: cleanLocation,
    max_participants: maxSlots,
    max_slots: maxSlots,
    registered_count: 0,
    current_participants: 0,
    fee: numericFee,
    status: 'OPEN',
    cover_image: String(cover_image || '').trim() || (
      normalizedType === 'PHOTOWALK'
        ? 'https://images.unsplash.com/photo-1528127269322-539801943592?w=800'
        : 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=800'
    ),
    description: String(description || '').trim() || 'Giao lưu chụp ảnh phim cùng cộng đồng MiniLab.',
    registrations: [],
  };

  const esc = (v) => String(v || '').replace(/'/g, "''");
  const startSql = validStart.toISOString().replace('T', ' ').slice(0, 19);
  const endSql = endDate.toISOString().replace('T', ' ').slice(0, 19);
  const dbHostId = Number(user.db_user_id) || 0;
  const insertRes = await runQuery(`
    DECLARE @hostUserId INT = ${dbHostId > 0 ? dbHostId : `(SELECT TOP 1 user_id FROM Users WHERE user_code = '${esc(newEvent.host_id)}' OR email = '${esc(newEvent.host_email)}')`};
    IF @hostUserId IS NOT NULL
    BEGIN
      INSERT INTO Event (event_code, host_id, event_type, title, description, venue, cover_image_url, start_at, end_at, capacity, fee, status)
      VALUES ('${esc(eventCode)}', @hostUserId, '${normalizedType}', N'${esc(newEvent.title)}', N'${esc(newEvent.description)}', N'${esc(newEvent.location)}', '${esc(newEvent.cover_image)}', '${startSql}', '${endSql}', ${maxSlots}, ${numericFee}, 'OPEN');
      SELECT CAST(SCOPE_IDENTITY() AS INT) AS new_event_id;
    END
  `).catch(() => null);

  if (insertRes?.recordset?.[0]?.new_event_id) {
    newEvent.db_event_id = Number(insertRes.recordset[0].new_event_id);
  }

  mockEvents.unshift(newEvent);

  return res.status(201).json({
    success: true,
    message: 'Tạo sự kiện Photowalk thành công!',
    data: enrichEventForUser(newEvent, user)
  });
};

exports.registerEvent = async (req, res) => {
  const { id } = req.params;
  const user = req.user || {};
  const event = mockEvents.find(e => e.event_id === id || String(e.db_event_id) === String(id));
  if (!event) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy sự kiện' });
  }

  if (isEventHost(event, user)) {
    return res.status(403).json({
      success: false,
      message: 'Bạn là người tổ chức (Host) nên không thể tự đăng ký Photowalk của chính mình.'
    });
  }

  if (!Array.isArray(event.registrations)) {
    event.registrations = [];
  }

  const activeRegs = getActiveEventRegistrations(event);
  if (activeRegs.some(r => matchesUserRecord(r, user))) {
    return res.status(400).json({
      success: false,
      message: 'Bạn đã đăng ký sự kiện này rồi.',
      data: enrichEventForUser(event, user)
    });
  }

  const maxSlots = Number(event.max_participants || event.max_slots || 20);
  if (activeRegs.length >= maxSlots) {
    return res.status(400).json({
      success: false,
      message: 'Sự kiện đã đủ số lượng người tham gia.',
      data: enrichEventForUser(event, user)
    });
  }

  const nowIso = new Date().toISOString();
  const newRegistration = {
    registration_id: `reg-${Date.now()}`,
    user_id: user.user_id || 'usr-001',
    db_user_id: Number(user.db_user_id) || 0,
    full_name: user.full_name || 'Thành viên MiniLab',
    email: user.email || '',
    phone: user.phone || '',
    avatar_url: user.avatar_url || 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
    status: 'REGISTERED',
    registered_at: nowIso,
  };

  event.registrations = event.registrations.filter(r => !matchesUserRecord(r, user));
  event.registrations.unshift(newRegistration);
  event.registered_count = getActiveEventRegistrations(event).length;
  event.current_participants = event.registered_count;

  const esc = (v) => String(v || '').replace(/'/g, "''");
  const dbEventId = Number(event.db_event_id) || 0;
  const dbUserId = Number(user.db_user_id) || 0;
  await runQuery(`
    DECLARE @targetEventId INT = ${dbEventId > 0 ? dbEventId : `(SELECT TOP 1 event_id FROM Event WHERE event_code = '${esc(event.event_id)}')`};
    DECLARE @targetUserId INT = ${dbUserId > 0 ? dbUserId : `(SELECT TOP 1 user_id FROM Users WHERE user_code = '${esc(user.user_id)}' OR email = '${esc(user.email)}')`};
    IF @targetEventId IS NOT NULL AND @targetUserId IS NOT NULL
    BEGIN
      IF EXISTS (SELECT 1 FROM Event_Registration WHERE event_id = @targetEventId AND user_id = @targetUserId)
        UPDATE Event_Registration
        SET status = 'REGISTERED', registered_at = SYSUTCDATETIME()
        WHERE event_id = @targetEventId AND user_id = @targetUserId;
      ELSE
        INSERT INTO Event_Registration (event_id, user_id, status)
        VALUES (@targetEventId, @targetUserId, 'REGISTERED');
    END
  `).catch(() => {});

  return res.json({
    success: true,
    message: 'Đăng ký tham gia sự kiện thành công!',
    data: enrichEventForUser(event, user)
  });
};

exports.unregisterEvent = async (req, res) => {
  const { id } = req.params;
  const user = req.user || {};
  const event = mockEvents.find(e => e.event_id === id || String(e.db_event_id) === String(id));
  if (!event) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy sự kiện' });
  }

  if (isEventHost(event, user)) {
    return res.status(403).json({
      success: false,
      message: 'Bạn là người tổ chức (Host) của sự kiện này.'
    });
  }

  if (!Array.isArray(event.registrations)) {
    event.registrations = [];
  }

  const activeRegs = getActiveEventRegistrations(event);
  if (!activeRegs.some(r => matchesUserRecord(r, user))) {
    return res.status(400).json({
      success: false,
      message: 'Bạn chưa đăng ký sự kiện này.',
      data: enrichEventForUser(event, user)
    });
  }

  event.registrations = event.registrations.filter(r => !matchesUserRecord(r, user));
  event.registered_count = getActiveEventRegistrations(event).length;
  event.current_participants = event.registered_count;

  const esc = (v) => String(v || '').replace(/'/g, "''");
  const dbEventId = Number(event.db_event_id) || 0;
  const dbUserId = Number(user.db_user_id) || 0;
  await runQuery(`
    DECLARE @targetEventId INT = ${dbEventId > 0 ? dbEventId : `(SELECT TOP 1 event_id FROM Event WHERE event_code = '${esc(event.event_id)}')`};
    DECLARE @targetUserId INT = ${dbUserId > 0 ? dbUserId : `(SELECT TOP 1 user_id FROM Users WHERE user_code = '${esc(user.user_id)}' OR email = '${esc(user.email)}')`};
    IF @targetEventId IS NOT NULL AND @targetUserId IS NOT NULL
    BEGIN
      UPDATE Event_Registration
      SET status = 'CANCELLED'
      WHERE event_id = @targetEventId AND user_id = @targetUserId;
    END
  `).catch(() => {});

  return res.json({
    success: true,
    message: 'Đã hủy đăng ký tham gia sự kiện.',
    data: enrichEventForUser(event, user)
  });
};

