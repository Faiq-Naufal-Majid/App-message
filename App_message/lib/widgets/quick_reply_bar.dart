import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Barisan chip pertanyaan cepat yang diambil dari topik populer di `abot/data.json`.
/// Memudahkan pengguna langsung mencoba chat tanpa harus mengetik panjang.
class QuickReplyBar extends StatelessWidget {
  final ValueChanged<String> onSelected;
  final bool enabled;

  const QuickReplyBar({
    super.key,
    required this.onSelected,
    this.enabled = true,
  });

  static const List<String> _suggestions = [
    'Halo',
    'Apa kabar?',
    'Kamu bisa apa?',
    'Apa itu vibe coding?',
    'Tips fokus saat ngoding',
    'Apa itu Cursor?',
    'Terima kasih',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        itemCount: _suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final label = _suggestions[index];
          return ActionChip(
            label: Text(
              label,
              style: const TextStyle(
                color: AppTheme.primaryGreenDark,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: AppTheme.primaryGreenSoft,
            side: BorderSide(
              color: AppTheme.primaryGreen.withValues(alpha: 0.35),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            onPressed: enabled ? () => onSelected(label) : null,
          );
        },
      ),
    );
  }
}
