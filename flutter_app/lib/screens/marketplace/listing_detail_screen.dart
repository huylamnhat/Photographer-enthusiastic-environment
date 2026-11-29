import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/mock/mock_test_assets.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/local_image_picker.dart';
import '../../models/listing_model.dart';
import '../../providers/auth_provider.dart';

class ListingDetailScreen extends StatefulWidget {
  final ListingModel? listing;
  final Map<String, dynamic>? listingData;

  const ListingDetailScreen({super.key, this.listing, this.listingData});

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  ListingModel? _liveListing;
  bool _loading = false;
  bool _buying = false;

  String get _listingId =>
      _liveListing?.listingId ??
      widget.listing?.listingId ??
      (widget.listingData?['id']?.toString() ?? '');

  @override
  void initState() {
    super.initState();
    _liveListing = widget.listing;
    if (_listingId.isNotEmpty) {
      _refreshDetail();
    }
  }

  Future<void> _refreshDetail() async {
    if (_listingId.isEmpty) return;
    setState(() => _loading = true);
    final fetched = await ApiService().getMarketplaceListingById(_listingId);
    if (!mounted) return;
    setState(() {
      if (fetched != null) {
        _liveListing = fetched;
      }
      _loading = false;
    });
  }

  String _formatVnd(double amount) {
    return '${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}đ';
  }

  Future<void> _openZalo(String rawUrlOrPhone, {String fallbackPhone = ''}) async {
    final target = rawUrlOrPhone.trim().isNotEmpty
        ? buildZaloLinkFromContact(rawUrlOrPhone)
        : buildZaloLinkFromContact(fallbackPhone);

    if (target.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa có số điện thoại / Zalo để mở trò chuyện.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final ok = await openUrlInNewTab(target);
    if (!mounted) return;
    if (!ok) {
      final copied = await copyTextSafe(fallbackPhone.isNotEmpty ? fallbackPhone : target);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không mở được Zalo trực tiếp. Đã sao chép liên hệ: $copied'),
        ),
      );
    }
  }

  Future<void> _showBuyConfirmationDialog(ListingModel current) async {
    final user = context.read<AuthProvider>().currentUser;
    final phoneCtrl = TextEditingController(text: user?.phone ?? '');
    final zaloCtrl = TextEditingController(text: user?.phone ?? '');
    final addressCtrl = TextEditingController(text: user?.address ?? '');
    final noteCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.shopping_bag_outlined, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text('Xác nhận đặt mua sản phẩm', style: AppTypography.cardTitle),
          ],
        ),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSunken,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(current.title, style: AppTypography.cardTitle.copyWith(fontSize: 13)),
                      const SizedBox(height: 2),
                      Text(
                        _formatVnd(current.price),
                        style: AppTypography.metric.copyWith(fontSize: 15, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Thông tin dưới đây sẽ gửi trực tiếp cho người bán (${current.sellerName}) để hai bên liên hệ & trao đổi qua Zalo:',
                  style: AppTypography.bodySmall.copyWith(fontSize: 11, color: AppColors.inkMuted),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Số điện thoại của bạn *',
                    hintText: 'VD: 0912345678',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: zaloCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Số Zalo liên hệ *',
                    hintText: 'Để người bán bấm nhắn Zalo trực tiếp',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Khu vực / Địa chỉ nhận máy',
                    hintText: 'VD: Quận Hoàn Kiếm, Hà Nội',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú cho người bán (tùy chọn)',
                    hintText: 'VD: Mình muốn hẹn xem máy cuối tuần này',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (phoneCtrl.text.trim().isEmpty && zaloCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Vui lòng nhập SĐT hoặc số Zalo để người bán liên hệ.'),
                    backgroundColor: AppColors.danger,
                  ),
                );
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('Xác nhận mua'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _buying = true);
    final res = await ApiService().buyMarketplaceListing(
      current.listingId,
      buyerPhone: phoneCtrl.text.trim(),
      buyerZalo: zaloCtrl.text.trim().isNotEmpty ? zaloCtrl.text.trim() : phoneCtrl.text.trim(),
      buyerAddress: addressCtrl.text.trim(),
      note: noteCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _buying = false);

    final updated = res['listing'] as ListingModel?;
    if (updated != null) {
      setState(() => _liveListing = updated);
    } else if (res['success'] == true) {
      await _refreshDetail();
    }

    if (!mounted) return;
    final ok = res['success'] == true;
    final msg = (res['message'] as String?)?.isNotEmpty == true
        ? res['message'] as String
        : (ok ? 'Đặt mua thành công!' : 'Không thể đặt mua lúc này.');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ok ? AppColors.success : AppColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthProvider>().currentUser;
    final listing = _liveListing ?? widget.listing;

    final title = listing?.title ?? (widget.listingData?['title'] ?? 'Thiết bị nhiếp ảnh phim');
    final price = listing != null
        ? _formatVnd(listing.price)
        : (widget.listingData?['price']?.toString() ?? '0đ');
    final condition = listing?.condition ?? (widget.listingData?['condition'] ?? 'Đã qua sử dụng');
    final category = listing?.category ?? (widget.listingData?['category'] ?? 'Máy ảnh Film');
    final location = listing?.location ?? (widget.listingData?['location'] ?? 'Việt Nam');
    final sellerName = listing?.sellerName ?? (widget.listingData?['seller'] ?? 'Người bán');
    final sellerAvatar = (listing?.sellerAvatar.isNotEmpty == true)
        ? listing!.sellerAvatar
        : (widget.listingData?['sellerAvatar']?.toString() ?? MockTestAssets.avatarCustomer);
    final sellerPhone = listing?.phoneContact ?? '';
    final sellerZalo = listing?.zaloContact.isNotEmpty == true ? listing!.zaloContact : sellerPhone;
    final sellerZaloUrl = listing?.resolvedSellerZaloUrl ?? buildZaloLinkFromContact(sellerZalo);
    final image = listing?.imageUrls.isNotEmpty == true
        ? listing!.imageUrls.first
        : (widget.listingData?['image']?.toString() ?? MockTestAssets.marketplaceCam1);
    final desc = listing?.description ?? (widget.listingData?['desc']?.toString() ?? '');

    final bool isSeller = (listing?.isSeller == true) ||
        (listing != null &&
            currentUser != null &&
            listing.sellerId.isNotEmpty &&
            listing.sellerId == currentUser.userId);
    final bool isBuyer = (listing?.isBuyer == true) ||
        (listing?.buyerInfo != null &&
            currentUser != null &&
            listing!.buyerInfo!.buyerId == currentUser.userId);
    final bool isSold = listing?.isSold == true || listing?.status == 'SOLD';
    final ListingBuyerInfo? buyerInfo = listing?.buyerInfo;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppColors.surfaceRaised,
            foregroundColor: AppColors.ink,
            elevation: 0,
            actions: [
              IconButton(
                tooltip: 'Làm mới trạng thái tin',
                onPressed: _loading ? null : _refreshDetail,
                icon: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh, size: 20),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  MockTestAssets.image(image, fit: BoxFit.cover),
                  Positioned(
                    top: 40,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSold
                            ? AppColors.danger
                            : (isSeller ? AppColors.primary : AppColors.secondary),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isSold
                            ? (isBuyer ? 'BẠN ĐÃ ĐẶT MUA' : 'ĐÃ CÓ NGƯỜI MUA')
                            : (isSeller ? 'TIN BẠN ĐĂNG BÁN' : 'ĐÃ TIỀN KIỂM KỸ THUẬT'),
                        style: AppTypography.dataMono.copyWith(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Price and title
                  Text(price, style: AppTypography.metric.copyWith(fontSize: 24, color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text(title, style: AppTypography.pageTitle.copyWith(fontSize: 18)),
                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSunken,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Text(category, style: AppTypography.labelCaps.copyWith(fontSize: 10)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSunken,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Text(condition, style: AppTypography.labelCaps.copyWith(fontSize: 10, color: AppColors.secondary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 1. SELLER VIEW: Buyer contact info card when product has been purchased
                  if (isSeller && buyerInfo != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.successBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.success),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.verified_outlined, size: 18, color: AppColors.success),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'THÔNG TIN NGƯỜI ĐẶT MUA SẢN PHẨM',
                                  style: AppTypography.labelCaps.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: MockTestAssets.image(
                                    buyerInfo.avatarUrl.isNotEmpty
                                        ? buyerInfo.avatarUrl
                                        : MockTestAssets.avatarCustomer,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(buyerInfo.fullName, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                                    if (buyerInfo.purchasedAt.isNotEmpty)
                                      Text(
                                        'Đặt mua lúc: ${buyerInfo.purchasedAt.replaceFirst('T', ' ').split('.').first}',
                                        style: AppTypography.dataMono.copyWith(fontSize: 10, color: AppColors.inkMuted),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildContactLine(Icons.phone_outlined, 'SĐT / Zalo', buyerInfo.zalo.isNotEmpty ? buyerInfo.zalo : buyerInfo.phone),
                          if (buyerInfo.email.isNotEmpty)
                            _buildContactLine(Icons.email_outlined, 'Email', buyerInfo.email),
                          if (buyerInfo.address.isNotEmpty)
                            _buildContactLine(Icons.location_on_outlined, 'Địa chỉ', buyerInfo.address),
                          if (buyerInfo.note.isNotEmpty)
                            _buildContactLine(Icons.notes_outlined, 'Ghi chú', buyerInfo.note),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _openZalo(
                                    buyerInfo.resolvedZaloUrl,
                                    fallbackPhone: buyerInfo.zalo.isNotEmpty ? buyerInfo.zalo : buyerInfo.phone,
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0068FF),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                  ),
                                  icon: const Icon(Icons.chat_rounded, size: 16),
                                  label: const Text('Nhắn Zalo người mua'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final c = await copyTextSafe(buyerInfo.zalo.isNotEmpty ? buyerInfo.zalo : buyerInfo.phone);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Đã sao chép SĐT/Zalo người mua: $c')),
                                  );
                                },
                                icon: const Icon(Icons.copy, size: 15),
                                label: const Text('Copy SĐT'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 2. BUYER VIEW: Confirmation banner & direct Zalo link with Seller
                  if (isBuyer) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.successBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.success),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.check_circle_outline, size: 18, color: AppColors.success),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'BẠN ĐÃ ĐẶT MUA SẢN PHẨM NÀY',
                                  style: AppTypography.labelCaps.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Người bán ($sellerName) đã nhận được thông tin liên hệ của bạn. Hãy bấm nút bên dưới để trao đổi trực tiếp qua Zalo về việc xem máy và nhận hàng.',
                            style: AppTypography.bodySmall.copyWith(fontSize: 12),
                          ),
                          if (sellerZalo.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildContactLine(Icons.phone_outlined, 'SĐT / Zalo người bán', sellerZalo),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _openZalo(sellerZaloUrl, fallbackPhone: sellerZalo),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0068FF),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                  ),
                                  icon: const Icon(Icons.chat_rounded, size: 16),
                                  label: const Text('Trao đổi Zalo với người bán'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final c = await copyTextSafe(sellerZalo);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Đã sao chép SĐT/Zalo người bán: $c')),
                                  );
                                },
                                icon: const Icon(Icons.copy, size: 15),
                                label: const Text('Copy'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Mechanical Inspection Checklist
                  Text('KIỂM TRA TÌNH TRẠNG MÁY', style: AppTypography.sectionHeading.copyWith(fontSize: 12)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSunken,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Column(
                      children: [
                        _buildAuditItem('Màn trập cơ khí (Shutter speeds)', 'Đúng tốc độ từ 1/4s đến 1/500s', true),
                        const SizedBox(height: 6),
                        _buildAuditItem('Hệ thống đo sáng (Light meter)', 'Kim đo sáng phản xạ nhạy theo khẩu độ', true),
                        const SizedBox(height: 6),
                        _buildAuditItem('Thấu kính & Lớp phủ (Coating)', 'Kính trong, không xước dăm, không rễ tre', true),
                        const SizedBox(height: 6),
                        _buildAuditItem('Mút xốp buồng tối (Light seals)', 'Đã thay mới mút nhung chống lọt sáng', true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Text('MÔ TẢ CHI TIẾT TỪ NGƯỜI BÁN', style: AppTypography.sectionHeading.copyWith(fontSize: 12)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Text(desc, style: AppTypography.bodySmall.copyWith(height: 1.4)),
                  ),
                  const SizedBox(height: 16),

                  // Seller profile card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: MockTestAssets.image(sellerAvatar, fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isSeller ? '$sellerName (Bạn)' : sellerName,
                                style: AppTypography.cardTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(location, style: AppTypography.labelCaps.copyWith(color: AppColors.inkMuted)),
                              if (sellerZalo.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    'Zalo / SĐT: $sellerZalo',
                                    style: AppTypography.dataMono.copyWith(fontSize: 11, color: const Color(0xFF0068FF)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSunken,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isSeller ? 'NGƯỜI BÁN' : 'ĐÃ XÁC MINH',
                            style: AppTypography.labelCaps.copyWith(fontSize: 9, color: AppColors.secondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: AppColors.surfaceRaised,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          child: _buildBottomActionBar(
            listing: listing,
            isSeller: isSeller,
            isBuyer: isBuyer,
            isSold: isSold,
            sellerZaloUrl: sellerZaloUrl,
            sellerZalo: sellerZalo,
            buyerInfo: buyerInfo,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActionBar({
    required ListingModel? listing,
    required bool isSeller,
    required bool isBuyer,
    required bool isSold,
    required String sellerZaloUrl,
    required String sellerZalo,
    required ListingBuyerInfo? buyerInfo,
  }) {
    if (isSeller) {
      if (buyerInfo != null) {
        return Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _openZalo(
                  buyerInfo.resolvedZaloUrl,
                  fallbackPhone: buyerInfo.zalo.isNotEmpty ? buyerInfo.zalo : buyerInfo.phone,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0068FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.chat_rounded, size: 17),
                label: Text('Nhắn Zalo người mua (${buyerInfo.fullName})', style: AppTypography.button),
              ),
            ),
          ],
        );
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.storefront_outlined, size: 16, color: AppColors.inkMuted),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Đây là sản phẩm bạn đăng bán — không thể tự bấm mua',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    if (isBuyer) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _openZalo(sellerZaloUrl, fallbackPhone: sellerZalo),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0068FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.chat_rounded, size: 17),
              label: Text('Trao đổi qua Zalo với người bán', style: AppTypography.button),
            ),
          ),
        ],
      );
    }

    if (isSold) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.dangerBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            'SẢN PHẨM ĐÃ CÓ NGƯỜI ĐẶT MUA',
            style: AppTypography.button.copyWith(color: AppColors.danger),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => _openZalo(sellerZaloUrl, fallbackPhone: sellerZalo),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF0068FF)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.chat_rounded, size: 16, color: Color(0xFF0068FF)),
                const SizedBox(width: 6),
                Text('Nhắn Zalo', style: AppTypography.button.copyWith(color: const Color(0xFF0068FF))),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: (_buying || listing == null) ? null : () => _showBuyConfirmationDialog(listing),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: _buying
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_bag_outlined, size: 16),
                      const SizedBox(width: 6),
                      Text('Mua ngay', style: AppTypography.button),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactLine(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppColors.inkMuted),
          const SizedBox(width: 6),
          Text('$label: ', style: AppTypography.bodySmall.copyWith(fontSize: 12, color: AppColors.inkMuted)),
          Expanded(
            child: SelectableText(
              value,
              style: AppTypography.bodySmall.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditItem(String label, String value, bool passed) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(passed ? Icons.check_circle : Icons.error, size: 14, color: passed ? AppColors.secondary : AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.cardTitle.copyWith(fontSize: 11)),
              Text(value, style: AppTypography.bodySmall.copyWith(fontSize: 10, color: AppColors.inkMuted)),
            ],
          ),
        ),
      ],
    );
  }
}
