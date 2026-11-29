import 'package:flutter/material.dart';
/// Nhãn hiển thị thông tin loại phim (Film Stock), khổ phim hoặc quy trình tráng
/// dùng bổ trợ cho các thẻ bài viết trong phân hệ Cộng đồng.
class CommunityFilmTagBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  const CommunityFilmTagBadge({
    super.key,
    required this.label,
    this.icon = Icons.camera_roll_outlined,
    this.backgroundColor = const Color(0xFFFFF7ED),
    this.foregroundColor = const Color(0xFF9A3412),
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
/// Dòng hiển thị nhanh chuyên mục, thời gian đăng và thời lượng đọc ước tính.
class CommunityReadingInfoRow extends StatelessWidget {
  final String categoryLabel;
  final String publishedLabel;
  final int readingMinutes;
  const CommunityReadingInfoRow({
    super.key,
    required this.categoryLabel,
    required this.publishedLabel,
    required this.readingMinutes,
  });
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          categoryLabel,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1D4ED8),
          ),
        ),
        const Text('•', style: TextStyle(color: Color(0xFF9CA3AF))),
        Text(
          publishedLabel,
          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
        const Text('•', style: TextStyle(color: Color(0xFF9CA3AF))),
        Text(
          '$readingMinutes phút đọc',
          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
      ],
    );
  }
}
