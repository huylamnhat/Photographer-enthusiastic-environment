const fs = require('fs');
const path = require('path');
const { mockListings, mockAuditLogs, mockNotifications } = require('../data/mockStore');
const { runQuery } = require('../config/db');

const UPLOADS_DIR = path.join(__dirname, '../../uploads');

function persistImageInput(imgStr, prefix = 'mkt') {
  const raw = String(imgStr || '').trim();
  if (!raw) return '';
  if (!raw.startsWith('data:image')) return raw;
  try {
    if (!fs.existsSync(UPLOADS_DIR)) {
      fs.mkdirSync(UPLOADS_DIR, { recursive: true });
    }
    const match = raw.match(/^data:image\/([a-zA-Z0-9+]+);base64,(.+)$/);
    if (!match) return raw;
    const extRaw = match[1].toLowerCase().replace('jpeg', 'jpg').replace('svg+xml', 'svg');
    const ext = ['jpg', 'png', 'webp', 'gif'].includes(extRaw) ? extRaw : 'jpg';
    const fileName = `${prefix}-${Date.now()}-${Math.floor(Math.random() * 10000)}.${ext}`;
    fs.writeFileSync(path.join(UPLOADS_DIR, fileName), Buffer.from(match[2], 'base64'));
    return `/uploads/${fileName}`;
  } catch (_) {
    return raw;
  }
}

function resolveCategoryId(cat) {
  const s = String(cat || '').toLowerCase();
  if (s.includes('rangefinder')) return 2;
  if (s.includes('slr')) return 3;
  if (s.includes('point')) return 4;
  if (s.includes('lens') || s.includes('ống kính')) return 5;
  return 2;
}

function buildZaloUrl(rawContact = '') {
  const raw = String(rawContact || '').trim();
  if (!raw) return '';
  if (/^https?:\/\/(www\.)?zalo\.me\//i.test(raw)) return raw;
  let digits = raw.replace(/[^0-9+]/g, '');
  if (digits.startsWith('+84')) {
    digits = `0${digits.slice(3)}`;
  } else if (digits.startsWith('84') && digits.length >= 10) {
    digits = `0${digits.slice(2)}`;
  }
  digits = digits.replace(/\D/g, '');
  return digits.length >= 8 ? `https://zalo.me/${digits}` : '';
}

function isListingSeller(listing, user) {
  if (!listing || !user) return false;
  if (listing.seller_id && user.user_id && String(listing.seller_id) === String(user.user_id)) {
    return true;
  }
  if (
    listing.seller_db_id &&
    user.db_user_id &&
    Number(listing.seller_db_id) > 0 &&
    Number(listing.seller_db_id) === Number(user.db_user_id)
  ) {
    return true;
  }
  if (
    listing.seller_email &&
    user.email &&
    String(listing.seller_email).toLowerCase() === String(user.email).toLowerCase()
  ) {
    return true;
  }
  return false;
}

function isListingBuyer(listing, user) {
  const buyer = listing?.buyer_info;
  if (!buyer || !user) return false;
  if (buyer.buyer_id && user.user_id && String(buyer.buyer_id) === String(user.user_id)) {
    return true;
  }
  if (
    buyer.buyer_db_id &&
    user.db_user_id &&
    Number(buyer.buyer_db_id) > 0 &&
    Number(buyer.buyer_db_id) === Number(user.db_user_id)
  ) {
    return true;
  }
  if (
    buyer.email &&
    user.email &&
    String(buyer.email).toLowerCase() === String(user.email).toLowerCase()
  ) {
    return true;
  }
  return false;
}

function enrichListingForUser(listing, user = {}) {
  const sellerFlag = isListingSeller(listing, user);
  const buyerFlag = isListingBuyer(listing, user);
  const isAdmin = String(user?.role || '').toUpperCase() === 'ADMIN';
  const isSold = listing.status === 'SOLD' || Boolean(listing.buyer_info);
  const sellerZalo = listing.zalo_contact || listing.phone_contact || '';
  const sellerZaloUrl = buildZaloUrl(sellerZalo);

  let exposedBuyerInfo = null;
  if (listing.buyer_info && (sellerFlag || buyerFlag || isAdmin)) {
    const buyerZalo = listing.buyer_info.zalo || listing.buyer_info.phone || '';
    exposedBuyerInfo = {
      ...listing.buyer_info,
      zalo: buyerZalo,
      zalo_url: listing.buyer_info.zalo_url || buildZaloUrl(buyerZalo),
    };
  }

  return {
    ...listing,
    status: isSold ? 'SOLD' : listing.status,
    is_seller: sellerFlag,
    is_buyer: buyerFlag,
    is_sold: isSold,
    seller_zalo_url: sellerZaloUrl,
    buyer_info: exposedBuyerInfo,
  };
}

exports.getAllListings = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const user = req.user || {};
  const { category, search, min_price, max_price, include_pending } = req.query;

  let results = mockListings.filter((l) => {
    if (include_pending === 'true') return true;
    return l.status === 'ACTIVE' || l.status === 'SOLD';
  });

  if (search) {
    const q = search.toLowerCase();
    results = results.filter(
      (l) =>
        l.title.toLowerCase().includes(q) ||
        l.description.toLowerCase().includes(q) ||
        l.location.toLowerCase().includes(q)
    );
  }

  if (category && category !== 'Tất cả') {
    results = results.filter((l) => l.category.toLowerCase().includes(category.toLowerCase()));
  }

  if (min_price) {
    results = results.filter((l) => l.price >= Number(min_price));
  }

  if (max_price) {
    results = results.filter((l) => l.price <= Number(max_price));
  }

  // Put ACTIVE items before SOLD items
  results.sort((a, b) => {
    const aSold = a.status === 'SOLD' || Boolean(a.buyer_info) ? 1 : 0;
    const bSold = b.status === 'SOLD' || Boolean(b.buyer_info) ? 1 : 0;
    return aSold - bSold;
  });

  const enriched = results.map((item) => enrichListingForUser(item, user));

  return res.json({
    success: true,
    count: enriched.length,
    data: enriched,
  });
};

exports.getListingById = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const { id } = req.params;
  const user = req.user || {};
  const item = mockListings.find(
    (l) => l.listing_id === id || (l.db_listing_id && String(l.db_listing_id) === String(id))
  );
  if (!item) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy tin đăng thiết bị' });
  }

  return res.json({
    success: true,
    data: enrichListingForUser(item, user),
  });
};

exports.buyListing = async (req, res) => {
  res.set('Cache-Control', 'no-store');
  const { id } = req.params;
  const user = req.user || {};
  const { buyer_phone, buyer_zalo, buyer_address, note } = req.body || {};

  const item = mockListings.find(
    (l) => l.listing_id === id || (l.db_listing_id && String(l.db_listing_id) === String(id))
  );
  if (!item) {
    return res.status(404).json({ success: false, message: 'Không tìm thấy sản phẩm này.' });
  }

  if (isListingSeller(item, user)) {
    return res.status(403).json({
      success: false,
      message: 'Bạn là người đăng bán nên không thể tự bấm mua sản phẩm của chính mình.',
    });
  }

  if (item.status === 'SOLD' || item.buyer_info) {
    return res.status(400).json({
      success: false,
      message: 'Sản phẩm này đã có người đặt mua.',
      data: enrichListingForUser(item, user),
    });
  }

  if (item.status !== 'ACTIVE') {
    return res.status(400).json({
      success: false,
      message: 'Tin đăng này hiện chưa sẵn sàng để giao dịch.',
    });
  }

  const finalPhone = String(buyer_phone || user.phone || '').trim();
  const finalZalo = String(buyer_zalo || finalPhone || user.phone || '').trim();
  const finalAddress = String(buyer_address || user.address || '').trim();
  const finalNote = String(note || '').trim();

  if (!finalPhone && !finalZalo) {
    return res.status(400).json({
      success: false,
      message: 'Vui lòng cung cấp số điện thoại / Zalo để người bán liên hệ trao đổi.',
    });
  }

  const now = new Date();
  const txnCode = `txn-${Date.now().toString().slice(-6)}`;
  const buyerInfo = {
    txn_id: txnCode,
    db_txn_id: 0,
    buyer_id: user.user_id || 'usr-001',
    buyer_db_id: Number(user.db_user_id) || 0,
    full_name: user.full_name || 'Khách mua MiniLab',
    phone: finalPhone || finalZalo,
    zalo: finalZalo || finalPhone,
    zalo_url: buildZaloUrl(finalZalo || finalPhone),
    email: user.email || '',
    address: finalAddress,
    note: finalNote,
    avatar_url: user.avatar_url || 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
    agreed_price: Number(item.price || 0),
    status: 'AGREED',
    purchased_at: now.toISOString(),
  };

  item.status = 'SOLD';
  item.buyer_info = buyerInfo;
  if (!Array.isArray(item.transactions)) {
    item.transactions = [];
  }
  item.transactions.unshift(buyerInfo);

  // Persist to SQL Server (Equipment_Listing -> SOLD + Marketplace_Transaction)
  const esc = (v) => String(v || '').replace(/'/g, "''");
  const dbListingId = Number(item.db_listing_id) || 0;
  const dbBuyerId = Number(user.db_user_id) || 0;
  const sqlRes = await runQuery(`
    DECLARE @targetListingId BIGINT = ${dbListingId > 0 ? dbListingId : `(SELECT TOP 1 listing_id FROM Equipment_Listing WHERE listing_code = '${esc(item.listing_id)}')`};
    DECLARE @targetBuyerId INT = ${dbBuyerId > 0 ? dbBuyerId : `(SELECT TOP 1 user_id FROM Users WHERE user_code = '${esc(buyerInfo.buyer_id)}' OR email = '${esc(buyerInfo.email)}')`};
    IF @targetListingId IS NOT NULL
    BEGIN
      UPDATE Equipment_Listing
      SET status = 'SOLD', updated_at = SYSUTCDATETIME()
      WHERE listing_id = @targetListingId;
      IF @targetBuyerId IS NOT NULL
      BEGIN
        INSERT INTO Marketplace_Transaction (listing_id, buyer_id, agreed_price, status)
        VALUES (@targetListingId, @targetBuyerId, ${Number(item.price || 0)}, 'AGREED');
        SELECT CAST(SCOPE_IDENTITY() AS BIGINT) AS new_txn_id;
      END
    END
  `).catch(() => null);

  if (sqlRes?.recordset?.[0]?.new_txn_id) {
    buyerInfo.db_txn_id = Number(sqlRes.recordset[0].new_txn_id);
  }

  // Push real-time notification to the Seller so they immediately receive Buyer info
  if (Array.isArray(mockNotifications)) {
    mockNotifications.unshift({
      id: `notif-mkt-${Date.now()}`,
      user_id: item.seller_id,
      customer_id: item.seller_id,
      recipient_email: item.seller_email || '',
      type: 'MARKETPLACE_SOLD',
      title: `Có người đặt mua: ${item.title}`,
      message: `${buyerInfo.full_name} vừa đặt mua "${item.title}". SĐT/Zalo: ${buyerInfo.zalo}${finalAddress ? ` • Địa chỉ: ${finalAddress}` : ''}${finalNote ? ` • Ghi chú: ${finalNote}` : ''}`,
      listing_id: item.listing_id,
      buyer_name: buyerInfo.full_name,
      buyer_phone: buyerInfo.phone,
      buyer_zalo_url: buyerInfo.zalo_url,
      created_at: now.toISOString(),
      is_read: false,
    });
  }

  mockAuditLogs.unshift({
    id: `LOG-${Date.now().toString().slice(-5)}`,
    timestamp: now.toISOString().replace('T', ' ').slice(0, 19),
    actor: `${buyerInfo.full_name} (BUYER)`,
    action: 'BUY_LISTING',
    entity: `Equipment_Listing #${item.listing_id}`,
    entity_name: 'Equipment_Listing',
    entity_id: item.listing_id,
    ip: req.ip || '127.0.0.1',
    oldVal: '{"status":"ACTIVE"}',
    newVal: JSON.stringify({
      status: 'SOLD',
      buyer_name: buyerInfo.full_name,
      buyer_phone: buyerInfo.phone,
      price: item.price,
    }),
  });

  return res.json({
    success: true,
    message: 'Đặt mua thành công! Người bán đã nhận được thông tin liên hệ của bạn — hai bên có thể trao đổi ngay qua Zalo.',
    data: enrichListingForUser(item, user),
  });
};

exports.createListing = (req, res) => {
  const user = req.user || {};
  const {
    title,
    category,
    condition,
    price,
    location,
    description,
    phone_contact,
    zalo_contact,
    image_urls,
    mechanical_checklist,
  } = req.body;

  if (!title || !String(title).trim() || !(Number(price) > 0)) {
    return res.status(400).json({ success: false, message: 'Vui lòng nhập tiêu đề và giá bán hợp lệ' });
  }

  const savedImages = Array.isArray(image_urls)
    ? image_urls
        .map((u, idx) => persistImageInput(u, `mkt-${Date.now().toString().slice(-4)}-${idx}`))
        .filter(Boolean)
    : [];

  const now = new Date();
  const finalImages = savedImages.length > 0
    ? savedImages
    : ['https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=800'];

  const cleanPhone = (phone_contact && String(phone_contact).trim())
    ? String(phone_contact).trim()
    : (user.phone || '0912345678');
  const cleanZalo = (zalo_contact && String(zalo_contact).trim())
    ? String(zalo_contact).trim()
    : cleanPhone;

  const newListing = {
    listing_id: `mkt-${Date.now().toString().slice(-5)}`,
    db_listing_id: 0,
    seller_id: user.user_id || 'usr-001',
    seller_db_id: Number(user.db_user_id) || 0,
    seller_name: user.full_name || 'Nguyễn Hoàng Anh',
    seller_email: user.email || '',
    seller_avatar: user.avatar_url || 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
    title: String(title).trim(),
    category: category || 'Máy ảnh Film',
    condition: (condition && String(condition).trim()) ? String(condition).trim() : '95% Hoạt động tốt',
    price: Number(price),
    status: 'PENDING_REVIEW',
    moderation_status: 'PENDING',
    location: (location && String(location).trim()) ? String(location).trim() : 'Hà Nội',
    phone_contact: cleanPhone,
    zalo_contact: cleanZalo,
    image_urls: finalImages,
    description: (description && String(description).trim()) ? String(description).trim() : 'Thiết bị hoạt động bình thường.',
    mechanical_checklist: mechanical_checklist || null,
    buyer_info: null,
    transactions: [],
    created_from_mobile: true,
    created_at: now.toISOString(),
  };

  mockListings.unshift(newListing);

  // Persist new Listing directly to SQL Server (FilmLabPlatform)
  const sellerDbId = Number(user.db_user_id) || 5;
  const catDbId = resolveCategoryId(newListing.category);
  const safeCode = newListing.listing_id.replace(/'/g, "''");
  const safeTitle = String(newListing.title || '').replace(/'/g, "''");
  const safeDesc = String(newListing.description || '').replace(/'/g, "''");
  const safeCond = String(newListing.condition || '').replace(/'/g, "''");
  const safeLoc = String(newListing.location || '').replace(/'/g, "''");
  const safePhone = String(newListing.phone_contact || '0912345678').replace(/'/g, "''");
  const safeZalo = String(newListing.zalo_contact || safePhone).replace(/'/g, "''");
  const imgInsertStatements = finalImages
    .slice(0, 6)
    .map((imgUrl, idx) => {
      const safeImg = String(imgUrl || '').slice(0, 490).replace(/'/g, "''");
      return `INSERT INTO Listing_Image (listing_id, image_url, sort_order) VALUES (@newListId, '${safeImg}', ${idx});`;
    })
    .join('\n      ');
  runQuery(`
    INSERT INTO Equipment_Listing (listing_code, seller_id, category_id, listing_type, title, description, item_condition, condition_note, price, location_text, contact_phone, contact_zalo, status)
    VALUES ('${safeCode}', ${sellerDbId}, ${catDbId}, 'SELL', N'${safeTitle}', N'${safeDesc}', 'GOOD', N'${safeCond}', ${Number(newListing.price) || 1000000}, N'${safeLoc}', '${safePhone}', '${safeZalo}', 'PENDING_REVIEW');
    DECLARE @newListId BIGINT = SCOPE_IDENTITY();
    IF @newListId IS NOT NULL
    BEGIN
      ${imgInsertStatements}
      SELECT CAST(@newListId AS BIGINT) AS new_listing_id;
    END
  `)
    .then((r) => {
      if (r?.recordset?.[0]?.new_listing_id) {
        newListing.db_listing_id = Number(r.recordset[0].new_listing_id);
      }
    })
    .catch(() => {});

  mockAuditLogs.unshift({
    id: `LOG-${Date.now().toString().slice(-5)}`,
    timestamp: now.toISOString().replace('T', ' ').slice(0, 19),
    actor: `${newListing.seller_name} (CUSTOMER)`,
    action: 'CREATE_LISTING',
    entity: `Equipment_Listing #${newListing.listing_id}`,
    entity_name: 'Equipment_Listing',
    entity_id: newListing.listing_id,
    ip: req.ip || '127.0.0.1',
    oldVal: '{}',
    newVal: JSON.stringify({ title: newListing.title, price: newListing.price, status: 'PENDING_REVIEW' }),
  });

  return res.status(201).json({
    success: true,
    message: 'Đăng tin thành công! Tin đang chờ Admin duyệt trước khi hiển thị công khai.',
    data: enrichListingForUser(newListing, user),
  });
};

exports.getMyListings = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const user = req.user || {};
  const list = user.user_id
    ? mockListings.filter((l) => isListingSeller(l, user)).map((l) => enrichListingForUser(l, user))
    : mockListings.map((l) => enrichListingForUser(l, user));
  return res.json({
    success: true,
    count: list.length,
    data: list,
  });
};

exports.getMyPurchases = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const user = req.user || {};
  const list = mockListings
    .filter((l) => isListingBuyer(l, user))
    .map((l) => enrichListingForUser(l, user));
  return res.json({
    success: true,
    count: list.length,
    data: list,
  });
};
