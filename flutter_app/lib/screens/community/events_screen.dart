import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/mock/mock_test_assets.dart';
import '../../core/services/api_service.dart';
import '../../models/community_model.dart';

Future<void> showCreatePhotowalkDialog(
  BuildContext context, {
  required VoidCallback onCreated,
}) async {
  final titleCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final capacityCtrl = TextEditingController(text: '20');
  final feeCtrl = TextEditingController(text: '0');
  String selectedType = 'PHOTOWALK';
  DateTime selectedDate = DateTime.now().add(const Duration(days: 7));
  bool submitting = false;

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final dateStr =
            '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';

        return AlertDialog(
          backgroundColor: AppColors.surfaceRaised,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Row(
            children: [
              Icon(Icons.directions_walk, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text('Tạo Photowalk / Sự kiện', style: AppTypography.cardTitle),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Photowalk'),
                          selected: selectedType == 'PHOTOWALK',
                          onSelected: (_) => setDialogState(() => selectedType = 'PHOTOWALK'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Workshop'),
                          selected: selectedType == 'WORKSHOP',
                          onSelected: (_) => setDialogState(() => selectedType = 'WORKSHOP'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tên sự kiện *',
                      hintText: 'VD: Photowalk Phố Cổ cuối tuần',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: locationCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Địa điểm tập trung *',
                      hintText: 'VD: Hồ Gươm, Hoàn Kiếm, Hà Nội',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Ngày tổ chức',
                        border: OutlineInputBorder(),
                        isDense: true,
                        suffixIcon: Icon(Icons.calendar_today, size: 16),
                      ),
                      child: Text(dateStr, style: AppTypography.bodySmall),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: capacityCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Số chỗ tối đa',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: feeCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Phí (VNĐ, 0 = Miễn phí)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Mô tả lịch trình',
                      hintText: 'Chia sẻ tuyến đường chụp, gợi ý loại phim...',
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
              onPressed: submitting ? null : () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: submitting
                  ? null
                  : () async {
                      final title = titleCtrl.text.trim();
                      final loc = locationCtrl.text.trim();
                      if (title.isEmpty || loc.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Vui lòng nhập tên sự kiện và địa điểm.'),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                        return;
                      }
                      setDialogState(() => submitting = true);
                      final res = await ApiService().createEvent(
                        title: title,
                        location: loc,
                        type: selectedType,
                        description: descCtrl.text.trim(),
                        date: selectedDate.toIso8601String(),
                        maxParticipants: int.tryParse(capacityCtrl.text.trim()) ?? 20,
                        fee: double.tryParse(feeCtrl.text.trim()) ?? 0,
                      );
                      if (!ctx.mounted) return;
                      setDialogState(() => submitting = false);
                      if (res['success'] == true) {
                        Navigator.pop(ctx);
                        onCreated();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              (res['message'] as String?)?.isNotEmpty == true
                                  ? res['message'] as String
                                  : 'Tạo Photowalk thành công!',
                            ),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              (res['message'] as String?)?.isNotEmpty == true
                                  ? res['message'] as String
                                  : 'Không thể tạo sự kiện.',
                            ),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Tạo sự kiện'),
            ),
          ],
        );
      },
    ),
  );
}

class PhotowalkListSection extends StatefulWidget {
  final ValueChanged<int>? onCountChanged;

  const PhotowalkListSection({super.key, this.onCountChanged});

  @override
  State<PhotowalkListSection> createState() => PhotowalkListSectionState();
}

class PhotowalkListSectionState extends State<PhotowalkListSection> {
  List<EventModel> _events = [];
  bool _isLoading = true;
  String _selectedFilter = 'Tất cả';
  final Set<String> _busyEventIds = {};
  Timer? _liveRefreshTimer;

  @override
  void initState() {
    super.initState();
    reload();
    _liveRefreshTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) {
        if (mounted) {
          reload(silent: true);
        }
      },
    );
  }

  @override
  void dispose() {
    _liveRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> reload({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() => _isLoading = true);
    }
    final events = await ApiService().getEvents();
    if (!mounted) return;
    setState(() {
      _events = events;
      _isLoading = false;
    });
    widget.onCountChanged?.call(events.length);
  }

  void _replaceEvent(EventModel updated) {
    final idx = _events.indexWhere((e) => e.eventId == updated.eventId);
    if (idx != -1) {
      setState(() {
        _events[idx] = updated;
      });
    } else {
      reload(silent: true);
    }
  }

  Future<void> _handleRegisterToggle(EventModel ev) async {
    if (ev.isHost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bạn là người tổ chức (Host) nên không thể tự đăng ký Photowalk của chính mình.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    if (_busyEventIds.contains(ev.eventId)) return;
    setState(() => _busyEventIds.add(ev.eventId));

    final res = ev.isRegistered
        ? await ApiService().unregisterFromEvent(ev.eventId)
        : await ApiService().registerForEvent(ev.eventId);

    if (!mounted) return;
    setState(() => _busyEventIds.remove(ev.eventId));

    final updated = res['event'] as EventModel?;
    if (updated != null) {
      _replaceEvent(updated);
    } else if (res['success'] == true) {
      await reload(silent: true);
    }

    if (!mounted) return;
    final ok = res['success'] == true;
    final msg = (res['message'] as String?)?.isNotEmpty == true
        ? res['message'] as String
        : (ok ? 'Cập nhật đăng ký thành công!' : 'Thao tác không thành công.');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ok ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Future<void> _showRegistrantsSheet(EventModel ev) async {
    List<EventRegistrationModel> registrants = List.of(ev.registrations);
    int liveCount = ev.registeredCount;
    int maxSlots = ev.maxSlots;
    bool loading = true;
    String? errorMsg;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) {
        bool initialized = false;

        Future<void> fetchLive(StateSetter setSheetState) async {
          setSheetState(() {
            loading = true;
            errorMsg = null;
          });
          final res = await ApiService().getEventRegistrations(ev.eventId);
          if (!sheetCtx.mounted) return;
          if (res['success'] == true) {
            final fetched = (res['registrations'] as List<EventRegistrationModel>?) ?? [];
            final count = (res['registered_count'] as int?) ?? fetched.length;
            final maxCap = (res['max_participants'] as int?) ?? ev.maxSlots;
            setSheetState(() {
              registrants = fetched;
              liveCount = count;
              maxSlots = maxCap > 0 ? maxCap : ev.maxSlots;
              loading = false;
            });
            if (mounted) {
              setState(() {
                ev.registeredCount = count;
                ev.registrations = fetched;
              });
            }
          } else {
            setSheetState(() {
              loading = false;
              errorMsg = (res['message'] as String?)?.isNotEmpty == true
                  ? res['message'] as String
                  : 'Không thể tải danh sách người đăng ký.';
            });
          }
        }

        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            if (!initialized) {
              initialized = true;
              Future.microtask(() => fetchLive(setSheetState));
            }

            return DraggableScrollableSheet(
              initialChildSize: 0.62,
              minChildSize: 0.4,
              maxChildSize: 0.9,
              expand: false,
              builder: (_, scrollCtrl) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 10, bottom: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DANH SÁCH NGƯỜI ĐĂNG KÝ',
                                style: AppTypography.labelCaps.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ev.title,
                                style: AppTypography.cardTitle.copyWith(fontSize: 15),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tổng đăng ký trực tiếp: $liveCount / $maxSlots người',
                                style: AppTypography.dataMono.copyWith(
                                  fontSize: 12,
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Làm mới danh sách',
                          onPressed: loading ? null : () => fetchLive(setSheetState),
                          icon: loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.refresh, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.outline),
                  Expanded(
                    child: loading && registrants.isEmpty
                        ? const Center(
                            child: CircularProgressIndicator(color: AppColors.primary),
                          )
                        : errorMsg != null
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    errorMsg!,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.bodySmall.copyWith(color: AppColors.danger),
                                  ),
                                ),
                              )
                            : registrants.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.people_outline, size: 40, color: AppColors.inkMuted),
                                          const SizedBox(height: 10),
                                          Text(
                                            'Chưa có thành viên nào đăng ký Photowalk này.',
                                            textAlign: TextAlign.center,
                                            style: AppTypography.bodySmall.copyWith(color: AppColors.inkMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    controller: scrollCtrl,
                                    padding: const EdgeInsets.all(16),
                                    itemCount: registrants.length,
                                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                                    itemBuilder: (_, idx) {
                                      final r = registrants[idx];
                                      final dateDisplay = r.registeredAt.isNotEmpty
                                          ? r.registeredAt.replaceFirst('T', ' ').split('.').first
                                          : '';
                                      return Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: AppColors.outline),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 24,
                                              height: 24,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: AppColors.surfaceSunken,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                '${idx + 1}',
                                                style: AppTypography.dataMono.copyWith(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(18),
                                              child: SizedBox(
                                                width: 36,
                                                height: 36,
                                                child: MockTestAssets.image(
                                                  r.avatarUrl.isNotEmpty
                                                      ? r.avatarUrl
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
                                                  Text(
                                                    r.fullName,
                                                    style: AppTypography.cardTitle.copyWith(fontSize: 13),
                                                  ),
                                                  if (r.phone.isNotEmpty)
                                                    Padding(
                                                      padding: const EdgeInsets.only(top: 2),
                                                      child: Row(
                                                        children: [
                                                          const Icon(Icons.phone_outlined, size: 12, color: AppColors.inkMuted),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            r.phone,
                                                            style: AppTypography.dataMono.copyWith(
                                                              fontSize: 11,
                                                              color: AppColors.inkMuted,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  if (r.email.isNotEmpty)
                                                    Padding(
                                                      padding: const EdgeInsets.only(top: 2),
                                                      child: Row(
                                                        children: [
                                                          const Icon(Icons.email_outlined, size: 12, color: AppColors.inkMuted),
                                                          const SizedBox(width: 4),
                                                          Expanded(
                                                            child: Text(
                                                              r.email,
                                                              style: AppTypography.bodySmall.copyWith(
                                                                fontSize: 11,
                                                                color: AppColors.inkMuted,
                                                              ),
                                                              overflow: TextOverflow.ellipsis,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  if (dateDisplay.isNotEmpty)
                                                    Padding(
                                                      padding: const EdgeInsets.only(top: 3),
                                                      child: Text(
                                                        'Đăng ký lúc: $dateDisplay',
                                                        style: AppTypography.dataMono.copyWith(
                                                          fontSize: 10,
                                                          color: AppColors.secondary,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: AppColors.successBg,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                'Đã đăng ký',
                                                style: AppTypography.labelCaps.copyWith(
                                                  fontSize: 9,
                                                  color: AppColors.success,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  List<EventModel> get _filteredEvents {
    return _events.where((ev) {
      switch (_selectedFilter) {
        case 'Photowalk':
          return ev.type.toUpperCase() == 'PHOTOWALK';
        case 'Workshop':
          return ev.type.toUpperCase() == 'WORKSHOP';
        case 'Tôi tổ chức':
          return ev.isHost;
        case 'Đã đăng ký':
          return ev.isRegistered;
        default:
          return true;
      }
    }).toList();
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = label),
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final filtered = _filteredEvents;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => reload(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Tất cả'),
                const SizedBox(width: 6),
                _buildFilterChip('Photowalk'),
                const SizedBox(width: 6),
                _buildFilterChip('Workshop'),
                const SizedBox(width: 6),
                _buildFilterChip('Tôi tổ chức'),
                const SizedBox(width: 6),
                _buildFilterChip('Đã đăng ký'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                children: [
                  const Icon(Icons.directions_walk, size: 36, color: AppColors.inkMuted),
                  const SizedBox(height: 10),
                  Text(
                    'Chưa có sự kiện Photowalk nào trong mục này.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(color: AppColors.inkMuted),
                  ),
                ],
              ),
            )
          else
            ...filtered.map(_buildEventCard),
        ],
      ),
    );
  }

  Widget _buildEventCard(EventModel ev) {
    final isBusy = _busyEventIds.contains(ev.eventId);
    final isFull = ev.registeredCount >= ev.maxSlots;
    final remaining = (ev.maxSlots - ev.registeredCount).clamp(0, ev.maxSlots);
    final progress = ev.maxSlots > 0 ? (ev.registeredCount / ev.maxSlots).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ev.isHost ? AppColors.primary : AppColors.outline,
          width: ev.isHost ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                child: SizedBox(
                  height: 165,
                  width: double.infinity,
                  child: MockTestAssets.image(
                    ev.coverImage.isNotEmpty ? ev.coverImage : MockTestAssets.samplePhoto2,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: ev.type.toUpperCase() == 'PHOTOWALK'
                        ? AppColors.infoBlue
                        : AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    ev.type.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (ev.isHost || ev.isRegistered)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: ev.isHost ? AppColors.primary : AppColors.success,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ev.isHost ? 'BẠN TỔ CHỨC' : 'ĐÃ ĐĂNG KÝ',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ev.title,
                  style: AppTypography.cardTitle.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 14, color: AppColors.primary),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Người tổ chức (Host): ${ev.organizerName}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: AppColors.inkMuted),
                    const SizedBox(width: 6),
                    Text(ev.date, style: AppTypography.dataMono.copyWith(fontSize: 12, color: AppColors.inkMuted)),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.inkMuted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        ev.location,
                        style: AppTypography.bodySmall.copyWith(color: AppColors.inkMuted),
                      ),
                    ),
                  ],
                ),
                if (ev.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    ev.description,
                    style: AppTypography.bodySmall.copyWith(height: 1.4, color: AppColors.ink),
                  ),
                ],
                const SizedBox(height: 12),

                // Live registration count box (visible directly to every user)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSunken,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.groups_outlined, size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                '${ev.registeredCount}/${ev.maxSlots} người đã đăng ký',
                                style: AppTypography.dataMono.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isFull ? AppColors.dangerBg : AppColors.successBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              isFull ? 'Đã đủ chỗ' : 'Còn $remaining chỗ',
                              style: AppTypography.labelCaps.copyWith(
                                fontSize: 10,
                                color: isFull ? AppColors.danger : AppColors.success,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: AppColors.outline,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isFull ? AppColors.danger : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 22, color: AppColors.outline),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ev.fee,
                            style: AppTypography.cardTitle.copyWith(
                              color: AppColors.primary,
                              fontSize: 15,
                            ),
                          ),
                          if (ev.isHost)
                            Text(
                              'Host không thể tự đăng ký',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 11,
                                color: AppColors.inkMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (ev.isHost)
                      ElevatedButton.icon(
                        onPressed: () => _showRegistrantsSheet(ev),
                        icon: const Icon(Icons.people_outline, size: 16),
                        label: Text('Xem người đăng ký (${ev.registeredCount})'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (ev.canViewRegistrations) ...[
                            IconButton(
                              tooltip: 'Xem danh sách đăng ký',
                              onPressed: () => _showRegistrantsSheet(ev),
                              icon: const Icon(Icons.people_outline, color: AppColors.secondary),
                            ),
                          ],
                          if (ev.isRegistered)
                            OutlinedButton(
                              onPressed: isBusy ? null : () => _handleRegisterToggle(ev),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.danger,
                                side: const BorderSide(color: AppColors.danger),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              ),
                              child: isBusy
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Text('HỦY ĐĂNG KÝ'),
                            )
                          else
                            ElevatedButton(
                              onPressed: (isFull || isBusy) ? null : () => _handleRegisterToggle(ev),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: AppColors.surfaceSunken,
                                disabledForegroundColor: AppColors.inkMuted,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              ),
                              child: isBusy
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(isFull ? 'ĐÃ ĐỦ CHỖ' : 'ĐĂNG KÝ NGAY'),
                            ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final GlobalKey<PhotowalkListSectionState> _listKey = GlobalKey<PhotowalkListSectionState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Photowalk & Workshop'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            tooltip: 'Làm mới',
            onPressed: () => _listKey.currentState?.reload(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Tạo Photowalk'),
        onPressed: () {
          showCreatePhotowalkDialog(
            context,
            onCreated: () => _listKey.currentState?.reload(),
          );
        },
      ),
      body: PhotowalkListSection(key: _listKey),
    );
  }
}
