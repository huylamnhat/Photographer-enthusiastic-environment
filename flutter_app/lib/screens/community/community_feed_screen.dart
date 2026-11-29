import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/mock/mock_test_assets.dart';
import '../../core/services/api_service.dart';
import '../../models/community_model.dart';
import 'post_detail_screen.dart';
import 'create_post_screen.dart';
import 'events_screen.dart';
import 'ai_assistant_screen.dart';
import 'profile_screen.dart';

class CommunityFeedScreen extends StatefulWidget {
  final int initialTabIndex;

  const CommunityFeedScreen({super.key, this.initialTabIndex = 0});

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey<PhotowalkListSectionState> _photowalkKey =
      GlobalKey<PhotowalkListSectionState>();

  String _selectedCategory = 'Tất cả';
  bool _loading = false;
  int _photowalkCount = 0;

  List<Map<String, dynamic>> _posts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
    );
    _tabController.addListener(() {
      if (mounted) {
        setState(() {});
        if (_tabController.index == 1 && !_tabController.indexIsChanging) {
          _photowalkKey.currentState?.reload(silent: true);
        }
      }
    });
    _loadPosts();
    _preloadPhotowalkCount();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _preloadPhotowalkCount() async {
    final events = await ApiService().getEvents();
    if (!mounted) return;
    setState(() => _photowalkCount = events.length);
  }

  Future<void> _loadPosts() async {
    setState(() => _loading = true);
    final res = await ApiService().getCommunityPosts();
    if (!mounted) return;
    if (res.isNotEmpty) {
      final mapped = res.map((p) {
        return {
          'id': p.postId,
          'model': p,
          'author': p.authorName,
          'avatar': p.authorAvatar.isNotEmpty ? p.authorAvatar : MockTestAssets.avatarCustomer,
          'badge': p.authorBadge.toUpperCase(),
          'time': p.createdAt.split('T').first,
          'title': p.title,
          'content': p.content,
          'category': p.category,
          'image': p.imageUrl.isNotEmpty ? p.imageUrl : MockTestAssets.samplePhoto2,
          'tags': ['#analog', '#minilab'],
          'likes': p.likesCount,
          'isLiked': p.isLiked,
          'comments': p.commentsCount,
        };
      }).toList();
      setState(() {
        _posts = mapped;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPhotowalkTab = _tabController.index == 1;
    final filtered = _posts.where((p) {
      if (_selectedCategory == 'Tất cả') return true;
      return p['category'].toString().toLowerCase().contains(_selectedCategory.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        titleSpacing: 16,
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'CỘNG ĐỒNG ANALOG',
              style: AppTypography.cardTitle.copyWith(letterSpacing: 1.0, fontSize: 14),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, size: 20, color: AppColors.primary),
            tooltip: 'Trợ lý AI Nhiếp ảnh (Gemini)',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
              );
            },
          ),
          IconButton(
            icon: _loading && !isPhotowalkTab
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh, size: 20, color: AppColors.primary),
            tooltip: isPhotowalkTab ? 'Làm mới Photowalk' : 'Làm mới diễn đàn',
            onPressed: () {
              if (isPhotowalkTab) {
                _photowalkKey.currentState?.reload();
              } else {
                _loadPosts();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, size: 20),
            tooltip: 'Hồ sơ & Cài đặt',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surfaceRaised,
              border: Border(
                top: BorderSide(color: AppColors.outline, width: 1),
                bottom: BorderSide(color: AppColors.outline, width: 1),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.inkMuted,
              indicatorColor: AppColors.primary,
              indicatorWeight: 2.5,
              labelStyle: AppTypography.cardTitle.copyWith(fontSize: 13),
              unselectedLabelStyle: AppTypography.bodySmall.copyWith(fontSize: 13),
              tabs: [
                const Tab(
                  height: 42,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.forum_outlined, size: 16),
                      SizedBox(width: 6),
                      Text('Diễn đàn'),
                    ],
                  ),
                ),
                Tab(
                  height: 42,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.directions_walk, size: 16),
                      const SizedBox(width: 6),
                      Text(_photowalkCount > 0 ? 'Photowalk ($_photowalkCount)' : 'Photowalk'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: Icon(isPhotowalkTab ? Icons.add_location_alt_outlined : Icons.edit, size: 18),
        label: Text(
          isPhotowalkTab ? 'Tạo Photowalk' : 'Soạn bài viết',
          style: AppTypography.button,
        ),
        onPressed: () async {
          if (isPhotowalkTab) {
            await showCreatePhotowalkDialog(
              context,
              onCreated: () => _photowalkKey.currentState?.reload(),
            );
          } else {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreatePostScreen()),
            );
            _loadPosts();
          }
        },
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildForumTab(filtered),
          PhotowalkListSection(
            key: _photowalkKey,
            onCountChanged: (count) {
              if (mounted && _photowalkCount != count) {
                setState(() => _photowalkCount = count);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildForumTab(List<Map<String, dynamic>> filtered) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadPosts,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Category Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildCatChip('Tất cả'),
                  const SizedBox(width: 6),
                  _buildCatChip('Kinh nghiệm chụp'),
                  const SizedBox(width: 6),
                  _buildCatChip('Review Film'),
                  const SizedBox(width: 6),
                  _buildCatChip('Phòng tối & Scan'),
                  const SizedBox(width: 6),
                  _buildCatChip('Hỏi đáp kỹ thuật'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Posts Feed
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final post = filtered[index];
                return InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PostDetailScreen(
                          post: post['model'] as CommunityPostModel?,
                          postData: post,
                        ),
                      ),
                    );
                    _loadPosts();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Author Strip
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: SizedBox(
                                  width: 32,
                                  height: 32,
                                  child: MockTestAssets.image(post['avatar'] as String, fit: BoxFit.cover),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(post['author'] as String, style: AppTypography.cardTitle.copyWith(fontSize: 12)),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: (post['badge'] as String).contains('KHÓA') || (post['badge'] as String).contains('VI PHẠM')
                                                ? AppColors.dangerBg
                                                : AppColors.surfaceSunken,
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                          child: Text(
                                            post['badge'] as String,
                                            style: AppTypography.labelCaps.copyWith(
                                              fontSize: 8,
                                              color: (post['badge'] as String).contains('KHÓA') || (post['badge'] as String).contains('VI PHẠM')
                                                  ? AppColors.danger
                                                  : AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(post['time'] as String, style: AppTypography.dataMono.copyWith(fontSize: 9, color: AppColors.inkMuted)),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                icon: const Icon(Icons.more_horiz, size: 18, color: AppColors.inkMuted),
                                onSelected: (val) async {
                                  if (val == 'report') {
                                    final ok = await ApiService().reportCommunityPost(
                                      post['id'] as String,
                                      'Báo cáo vi phạm nội dung / spam từ người dùng Mobile',
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        backgroundColor: ok ? AppColors.secondary : AppColors.danger,
                                        content: Text(
                                          ok
                                              ? 'Đã gửi báo cáo bài viết sang Bảng Kiểm duyệt Admin!'
                                              : 'Lỗi khi gửi báo cáo.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'report',
                                    child: Text('Báo cáo vi phạm (Gửi Admin)'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Title & Summary
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(post['title'] as String, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                              const SizedBox(height: 6),
                              Text(
                                post['content'] as String,
                                style: AppTypography.bodySmall.copyWith(height: 1.4),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Image attachment
                        if (post['image'] != null)
                          SizedBox(
                            height: 180,
                            child: MockTestAssets.image(post['image'] as String, fit: BoxFit.cover),
                          ),

                        // Tags & Metrics footer
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Wrap(
                                spacing: 4,
                                children: (post['tags'] as List).map((t) {
                                  return Text(t, style: AppTypography.dataMono.copyWith(fontSize: 10, color: AppColors.secondary));
                                }).toList(),
                              ),
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () async {
                                      final res = await ApiService().likeCommunityPost(post['id'] as String);
                                      if (!mounted || res == null) return;
                                      setState(() {
                                        post['isLiked'] = res['is_liked'] == true;
                                        post['likes'] = res['likes_count'] ?? post['likes'];
                                        if (post['model'] is CommunityPostModel) {
                                          final m = post['model'] as CommunityPostModel;
                                          m.isLiked = res['is_liked'] == true;
                                          m.likesCount = (res['likes_count'] as num?)?.toInt() ?? m.likesCount;
                                        }
                                      });
                                    },
                                    child: Row(
                                      children: [
                                        Icon(
                                          post['isLiked'] == true ? Icons.favorite : Icons.favorite_border,
                                          size: 16,
                                          color: post['isLiked'] == true ? Colors.redAccent : AppColors.inkMuted,
                                        ),
                                        const SizedBox(width: 4),
                                        Text('${post['likes']}', style: AppTypography.dataMono.copyWith(fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.chat_bubble_outline, size: 14, color: AppColors.inkMuted),
                                  const SizedBox(width: 4),
                                  Text('${post['comments']}', style: AppTypography.dataMono.copyWith(fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatChip(String label) {
    final isSelected = _selectedCategory == label;
    return InkWell(
      onTap: () => setState(() => _selectedCategory = label),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.outline),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTypography.labelCaps.copyWith(
              fontSize: 10,
              color: isSelected ? Colors.white : AppColors.ink,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
