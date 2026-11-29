import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../home/lab_detail_screen.dart';
import 'events_screen.dart';
import 'post_detail_screen.dart';

class _AiChatMessage {
  final bool isUser;
  final String text;
  final String? mode;
  final List<Map<String, dynamic>> referencedLabs;
  final List<Map<String, dynamic>> referencedPosts;
  final List<Map<String, dynamic>> referencedEvents;

  const _AiChatMessage({
    required this.isUser,
    required this.text,
    this.mode,
    this.referencedLabs = const [],
    this.referencedPosts = const [],
    this.referencedEvents = const [],
  });
}

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  bool _isSending = false;
  bool _geminiConfigured = false;
  String _activeModel = 'gemini-2.5-flash';

  List<String> _suggestions = const [
    'Gợi ý loại film chụp chân dung ban đêm ít hạt?',
    'Lab nào tráng C-41 hoặc ECN-2 uy tín ở Hà Nội?',
    'Người mới chơi máy film cơ nên bắt đầu từ đâu?',
    'Có sự kiện Photowalk hay Workshop nào sắp diễn ra không?',
  ];

  final List<_AiChatMessage> _messages = [
    const _AiChatMessage(
      isUser: false,
      text:
          'Xin chào! Mình là Trợ lý AI Nhiếp ảnh Phim của MiniLab.\n\nBạn có thể hỏi mình về cách chọn cuộn film, kỹ thuật đo sáng, chọn Film Lab phù hợp trong hệ thống, tìm bài viết chuyên gia hoặc lịch Photowalk sắp tới nhé!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    final status = await ApiService().getAiStatus();
    if (!mounted) return;
    setState(() {
      _geminiConfigured = status['configured'] == true;
      if (status['model'] is String && (status['model'] as String).isNotEmpty) {
        _activeModel = status['model'] as String;
      }
      if (status['suggested_questions'] is List &&
          (status['suggested_questions'] as List).isNotEmpty) {
        _suggestions = (status['suggested_questions'] as List)
            .map((e) => e.toString())
            .toList();
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _isSending) return;

    final historyPayload = _messages
        .skip(1)
        .map((m) => {'role': m.isUser ? 'user' : 'model', 'text': m.text})
        .toList();

    _inputCtrl.clear();
    setState(() {
      _messages.add(_AiChatMessage(isUser: true, text: text));
      _isSending = true;
    });
    _scrollToBottom();

    final res = await ApiService().chatWithAi(text, history: historyPayload);
    if (!mounted) return;

    if (res['success'] == true && res['data'] is Map) {
      final data = Map<String, dynamic>.from(res['data'] as Map);
      final labs = (data['referenced_labs'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final posts = (data['referenced_posts'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final events = (data['referenced_events'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      setState(() {
        _geminiConfigured = data['configured'] == true;
        if (data['model'] is String && (data['model'] as String).isNotEmpty) {
          _activeModel = data['model'] as String;
        }
        _messages.add(
          _AiChatMessage(
            isUser: false,
            text: (data['reply'] ?? 'Mình chưa có câu trả lời phù hợp.').toString(),
            mode: data['mode']?.toString(),
            referencedLabs: labs,
            referencedPosts: posts,
            referencedEvents: events,
          ),
        );
        _isSending = false;
      });
    } else {
      setState(() {
        _messages.add(
          _AiChatMessage(
            isUser: false,
            text: (res['message'] ?? 'Không thể kết nối Trợ lý AI lúc này.').toString(),
          ),
        );
        _isSending = false;
      });
    }
    _scrollToBottom();
  }

  Future<void> _openPostById(String postId) async {
    final post = await ApiService().getCommunityPostById(postId);
    if (!mounted) return;
    if (post != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PostDetailScreen(post: post)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy chi tiết bài viết này.')),
      );
    }
  }

  void _clearChat() {
    setState(() {
      _messages.removeRange(1, _messages.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.outline, height: 1),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outline),
              ),
              child: const Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TRỢ LÝ AI NHIẾP ẢNH',
                    style: AppTypography.cardTitle.copyWith(fontSize: 13, letterSpacing: 0.6),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _geminiConfigured ? AppColors.success : AppColors.warning,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          _geminiConfigured
                              ? 'Gemini AI ($_activeModel) • Dữ liệu MiniLab'
                              : 'Chế độ tra cứu nhanh • Chờ GEMINI_API_KEY',
                          style: AppTypography.dataMono.copyWith(
                            fontSize: 10,
                            color: AppColors.inkMuted,
                          ),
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
        actions: [
          if (_messages.length > 1)
            IconButton(
              tooltip: 'Xóa cuộc trò chuyện',
              onPressed: _isSending ? null : _clearChat,
              icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.inkMuted),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              itemCount: _messages.length + (_isSending ? 1 : 0) + (_messages.length == 1 ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < _messages.length) {
                  return _buildMessageBubble(_messages[index]);
                }
                if (_messages.length == 1 && index == 1 && !_isSending) {
                  return _buildSuggestionsPanel();
                }
                return _buildTypingBubble();
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildSuggestionsPanel() {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GỢI Ý CÂU HỎI NHANH',
            style: AppTypography.labelCaps.copyWith(
              fontSize: 10,
              color: AppColors.inkMuted,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _suggestions.map((q) {
              return InkWell(
                onTap: () => _sendMessage(q),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, size: 13, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          q,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(_AiChatMessage msg) {
    if (msg.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 320),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
              bottomLeft: Radius.circular(14),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            msg.text,
            style: AppTypography.bodySmall.copyWith(
              color: Colors.white,
              height: 1.45,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outline),
            ),
            child: const Icon(Icons.auto_awesome, size: 15, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                      bottomRight: Radius.circular(14),
                    ),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: SelectableText(
                    msg.text,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.ink,
                      height: 1.5,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (msg.referencedLabs.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'FILM LAB GỢI Ý TRONG HỆ THỐNG',
                    style: AppTypography.labelCaps.copyWith(
                      fontSize: 9,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: msg.referencedLabs.map((lab) {
                      final labId = (lab['lab_id'] ?? '').toString();
                      final name = (lab['name'] ?? 'Film Lab').toString();
                      final rating = lab['rating'] ?? 4.8;
                      return ActionChip(
                        avatar: const Icon(Icons.science_outlined, size: 15, color: AppColors.primary),
                        backgroundColor: AppColors.surfaceRaised,
                        side: const BorderSide(color: AppColors.outline),
                        label: Text(
                          '$name • $rating★',
                          style: AppTypography.bodySmall.copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                        onPressed: labId.isEmpty
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LabDetailScreen(labId: labId),
                                  ),
                                );
                              },
                      );
                    }).toList(),
                  ),
                ],
                if (msg.referencedPosts.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'BÀI VIẾT CHUYÊN GIA THAM KHẢO',
                    style: AppTypography.labelCaps.copyWith(
                      fontSize: 9,
                      color: AppColors.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ...msg.referencedPosts.map((post) {
                    final postId = (post['post_id'] ?? '').toString();
                    final title = (post['title'] ?? '').toString();
                    final author = (post['author_name'] ?? 'Cộng đồng').toString();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: InkWell(
                        onTap: postId.isEmpty ? null : () => _openPostById(postId),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSunken,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.article_outlined, size: 15, color: AppColors.secondary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: AppTypography.cardTitle.copyWith(fontSize: 12),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      author,
                                      style: AppTypography.dataMono.copyWith(
                                        fontSize: 10,
                                        color: AppColors.inkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, size: 16, color: AppColors.inkMuted),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
                if (msg.referencedEvents.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'PHOTOWALK & WORKSHOP LIÊN QUAN',
                    style: AppTypography.labelCaps.copyWith(
                      fontSize: 9,
                      color: AppColors.infoBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ...msg.referencedEvents.map((ev) {
                    final title = (ev['title'] ?? '').toString();
                    final count = ev['registered_count'] ?? 0;
                    final maxSlots = ev['max_slots'] ?? 20;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const EventsScreen()),
                          );
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceRaised,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.directions_walk, size: 15, color: AppColors.infoBlue),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '$title ($count/$maxSlots người)',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(Icons.chevron_right, size: 16, color: AppColors.inkMuted),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outline),
            ),
            child: const Icon(Icons.auto_awesome, size: 15, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                Text(
                  'Trợ lý AI đang tổng hợp câu trả lời...',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.inkMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputCtrl,
                enabled: !_isSending,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Hỏi về loại film, kỹ thuật chụp, Film Lab...',
                  hintStyle: AppTypography.bodySmall.copyWith(color: AppColors.inkMuted),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: const BorderSide(color: AppColors.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: const BorderSide(color: AppColors.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 44,
              width: 44,
              child: ElevatedButton(
                onPressed: _isSending ? null : () => _sendMessage(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                  elevation: 0,
                ),
                child: const Icon(Icons.send_rounded, size: 19),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
