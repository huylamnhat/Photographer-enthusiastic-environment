String buildZaloLinkFromContact(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  var digits = trimmed.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.startsWith('+84')) {
    digits = '0${digits.substring(3)}';
  } else if (digits.startsWith('84') && digits.length >= 10) {
    digits = '0${digits.substring(2)}';
  }
  digits = digits.replaceAll(RegExp(r'\D'), '');
  return digits.length >= 8 ? 'https://zalo.me/$digits' : '';
}

class ListingBuyerInfo {
  final String txnId;
  final String buyerId;
  final String fullName;
  final String phone;
  final String zalo;
  final String zaloUrl;
  final String email;
  final String address;
  final String note;
  final String avatarUrl;
  final double agreedPrice;
  final String status;
  final String purchasedAt;

  ListingBuyerInfo({
    required this.txnId,
    required this.buyerId,
    required this.fullName,
    required this.phone,
    required this.zalo,
    required this.zaloUrl,
    required this.email,
    required this.address,
    required this.note,
    required this.avatarUrl,
    required this.agreedPrice,
    required this.status,
    required this.purchasedAt,
  });

  String get resolvedZaloUrl {
    if (zaloUrl.isNotEmpty) return zaloUrl;
    return buildZaloLinkFromContact(zalo.isNotEmpty ? zalo : phone);
  }

  factory ListingBuyerInfo.fromJson(Map<String, dynamic> json) {
    final phone = (json['phone'] ?? '').toString();
    final zalo = (json['zalo'] ?? phone).toString();
    final rawUrl = (json['zalo_url'] ?? '').toString();
    return ListingBuyerInfo(
      txnId: (json['txn_id'] ?? '').toString(),
      buyerId: (json['buyer_id'] ?? '').toString(),
      fullName: (json['full_name'] ?? 'Người mua MiniLab').toString(),
      phone: phone,
      zalo: zalo,
      zaloUrl: rawUrl.isNotEmpty ? rawUrl : buildZaloLinkFromContact(zalo.isNotEmpty ? zalo : phone),
      email: (json['email'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      avatarUrl: (json['avatar_url'] ?? '').toString(),
      agreedPrice: (json['agreed_price'] is num) ? (json['agreed_price'] as num).toDouble() : 0.0,
      status: (json['status'] ?? 'AGREED').toString(),
      purchasedAt: (json['purchased_at'] ?? '').toString(),
    );
  }
}

class ListingModel {
  final String listingId;
  final String sellerId;
  final String sellerName;
  final String sellerAvatar;
  final String title;
  final String category;
  final String condition;
  final double price;
  final String status;
  final String location;
  final String phoneContact;
  final String zaloContact;
  final String sellerZaloUrl;
  final List<String> imageUrls;
  final String description;
  final String createdAt;
  final bool isSeller;
  final bool isBuyer;
  final bool isSold;
  final ListingBuyerInfo? buyerInfo;

  ListingModel({
    required this.listingId,
    required this.sellerId,
    required this.sellerName,
    required this.sellerAvatar,
    required this.title,
    required this.category,
    required this.condition,
    required this.price,
    required this.status,
    required this.location,
    required this.phoneContact,
    required this.zaloContact,
    this.sellerZaloUrl = '',
    required this.imageUrls,
    required this.description,
    required this.createdAt,
    this.isSeller = false,
    this.isBuyer = false,
    this.isSold = false,
    this.buyerInfo,
  });

  String get resolvedSellerZaloUrl {
    if (sellerZaloUrl.isNotEmpty) return sellerZaloUrl;
    return buildZaloLinkFromContact(zaloContact.isNotEmpty ? zaloContact : phoneContact);
  }

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    final phone = (json['phone_contact'] ?? '').toString();
    final zalo = (json['zalo_contact'] ?? phone).toString();
    final rawSellerZaloUrl = (json['seller_zalo_url'] ?? '').toString();
    final statusStr = (json['status'] ?? 'ACTIVE').toString();
    final buyerRaw = json['buyer_info'];
    final parsedBuyer = buyerRaw is Map
        ? ListingBuyerInfo.fromJson(Map<String, dynamic>.from(buyerRaw))
        : null;
    final soldFlag = json['is_sold'] == true || statusStr == 'SOLD' || parsedBuyer != null;

    return ListingModel(
      listingId: (json['listing_id'] ?? '').toString(),
      sellerId: (json['seller_id'] ?? '').toString(),
      sellerName: (json['seller_name'] ?? 'Người bán').toString(),
      sellerAvatar: (json['seller_avatar'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? 'Máy ảnh Film').toString(),
      condition: (json['condition'] ?? 'Đã qua sử dụng').toString(),
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : 0.0,
      status: statusStr,
      location: (json['location'] ?? 'Toàn quốc').toString(),
      phoneContact: phone,
      zaloContact: zalo,
      sellerZaloUrl: rawSellerZaloUrl.isNotEmpty
          ? rawSellerZaloUrl
          : buildZaloLinkFromContact(zalo.isNotEmpty ? zalo : phone),
      imageUrls: List<String>.from(json['image_urls'] ?? []),
      description: (json['description'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      isSeller: json['is_seller'] == true,
      isBuyer: json['is_buyer'] == true,
      isSold: soldFlag,
      buyerInfo: parsedBuyer,
    );
  }
}
