import 'package:flutter/material.dart';
import '../../core/mock/mock_test_assets.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/local_image_picker.dart';
import '../../models/listing_model.dart';
import 'listing_detail_screen.dart';

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _loading = true;
  List<ListingModel> _myListings = [];
  List<ListingModel> _myPurchases = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      ApiService().getMyMarketplaceListings(),
      ApiService().getMyMarketplacePurchases(),
    ]);
    if (!mounted) return;
    setState(() {
      _myListings = results[0];
      _myPurchases = results[1];
      _loading = false;
    });
  }

  String _formatVnd(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}đ';
  }

  Future<void> _openZalo(String rawUrlOrPhone, {String fallbackPhone = ''}) async {
    final target = rawUrlOrPhone.trim().isNotEmpty
        ? buildZaloLinkFromContact(rawUrlOrPhone)
        : buildZaloLinkFromContact(fallbackPhone);
    if (target.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa có số Zalo để mở.')),
      );
      return;
    }
    final ok = await openUrlInNewTab(target);
    if (!mounted) return;
    if (!ok) {
      final copied = await copyTextSafe(fallbackPhone.isNotEmpty ? fallbackPhone : target);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã sao chép số Zalo: $copied')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        titleSpacing: 16,
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'QUẢN LÝ MUA BÁN CÁ NHÂN',
          style: AppTypography.cardTitle.copyWith(fontSize: 13),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20, color: AppColors.primary),
            onPressed: _loadData,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surfaceRaised,
              border: Border(
                top: BorderSide(color: AppColors.outline),
                bottom: BorderSide(color: AppColors.outline),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.inkMuted,
              indicatorColor: AppColors.primary,
              labelStyle: AppTypography.cardTitle.copyWith(fontSize: 12),
              tabs: [
                Tab(text: 'Tin tôi bán (${_myListings.length})'),
                Tab(text: 'Tôi đã mua (${_myPurchases.length})'),
              ],
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildSellingTab(),
                _buildPurchasesTab(),
              ],
            ),
    );
  }

  Widget _buildSellingTab() {
    if (_myListings.isEmpty) {
      return Center(
        child: Text('Bạn chưa đăng bán sản phẩm nào.', style: AppTypography.bodySmall),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _myListings.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = _myListings[index];
          final isPending = item.status == 'PENDING_REVIEW';
          final isRejected = item.status == 'REJECTED';
          final isSold = item.isSold || item.status == 'SOLD';

          final statusLabel = isSold
              ? 'ĐÃ CÓ NGƯỜI MUA'
              : (isPending ? 'CHỜ ADMIN DUYỆT' : (isRejected ? 'BỊ TỪ CHỐI' : 'ĐANG HIỂN THỊ'));
          final statusColor = isSold
              ? AppColors.success
              : (isPending ? AppColors.primary : (isRejected ? AppColors.danger : AppColors.secondary));

          return InkWell(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ListingDetailScreen(listing: item)),
              );
              _loadData();
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSold ? AppColors.success : AppColors.outline,
                  width: isSold ? 1.3 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: MockTestAssets.image(
                            item.imageUrls.isNotEmpty ? item.imageUrls.first : MockTestAssets.marketplaceCam1,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: AppTypography.cardTitle.copyWith(fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatVnd(item.price),
                              style: AppTypography.metric.copyWith(fontSize: 14, color: AppColors.primary),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    statusLabel,
                                    style: AppTypography.dataMono.copyWith(
                                      fontSize: 9,
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    item.category,
                                    style: AppTypography.labelCaps.copyWith(fontSize: 9, color: AppColors.inkMuted),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (item.buyerInfo != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.successBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Người mua: ${item.buyerInfo!.fullName}',
                            style: AppTypography.cardTitle.copyWith(fontSize: 12, color: AppColors.success),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'SĐT / Zalo: ${item.buyerInfo!.zalo.isNotEmpty ? item.buyerInfo!.zalo : item.buyerInfo!.phone}',
                            style: AppTypography.dataMono.copyWith(fontSize: 11, color: AppColors.ink),
                          ),
                          if (item.buyerInfo!.address.isNotEmpty)
                            Text(
                              'Địa chỉ: ${item.buyerInfo!.address}',
                              style: AppTypography.bodySmall.copyWith(fontSize: 11, color: AppColors.inkMuted),
                            ),
                          if (item.buyerInfo!.note.isNotEmpty)
                            Text(
                              'Ghi chú: ${item.buyerInfo!.note}',
                              style: AppTypography.bodySmall.copyWith(fontSize: 11, color: AppColors.inkMuted),
                            ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => _openZalo(
                                  item.buyerInfo!.resolvedZaloUrl,
                                  fallbackPhone: item.buyerInfo!.zalo.isNotEmpty
                                      ? item.buyerInfo!.zalo
                                      : item.buyerInfo!.phone,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0068FF),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                ),
                                icon: const Icon(Icons.chat_rounded, size: 14),
                                label: const Text('Nhắn Zalo người mua', style: TextStyle(fontSize: 11)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPurchasesTab() {
    if (_myPurchases.isEmpty) {
      return Center(
        child: Text('Bạn chưa đặt mua sản phẩm nào.', style: AppTypography.bodySmall),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _myPurchases.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = _myPurchases[index];
          final sellerContact = item.zaloContact.isNotEmpty ? item.zaloContact : item.phoneContact;
          return InkWell(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ListingDetailScreen(listing: item)),
              );
              _loadData();
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: MockTestAssets.image(
                            item.imageUrls.isNotEmpty ? item.imageUrls.first : MockTestAssets.marketplaceCam1,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: AppTypography.cardTitle.copyWith(fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatVnd(item.price),
                              style: AppTypography.metric.copyWith(fontSize: 14, color: AppColors.primary),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Người bán: ${item.sellerName} • $sellerContact',
                              style: AppTypography.bodySmall.copyWith(fontSize: 11, color: AppColors.inkMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _openZalo(
                          item.resolvedSellerZaloUrl,
                          fallbackPhone: sellerContact,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0068FF),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        icon: const Icon(Icons.chat_rounded, size: 14),
                        label: const Text('Nhắn Zalo người bán', style: TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
