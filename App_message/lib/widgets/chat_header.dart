import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Header hijau khas referensi desain dengan avatar SiBot di tengah,
/// ditambah badge status online serta tombol reset chat & pengaturan server.
class ChatHeader extends StatelessWidget {
  final bool isTyping;
  final VoidCallback onResetChat;
  final VoidCallback onOpenSettings;

  const ChatHeader({
    super.key,
    required this.isTyping,
    required this.onResetChat,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF83BC48),
            AppTheme.primaryGreen,
            AppTheme.primaryGreenDark,
          ],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreenDark.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Tombol aksi kiri (reset percakapan) & kanan (pengaturan API)
          Positioned(
            top: 0,
            left: 0,
            child: _HeaderIconButton(
              icon: Icons.refresh_rounded,
              tooltip: 'Mulai percakapan baru',
              onTap: onResetChat,
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: _HeaderIconButton(
              icon: Icons.tune_rounded,
              tooltip: 'Pengaturan Server API',
              onTap: onOpenSettings,
            ),
          ),

          // Avatar bulat & identitas SiBot di tengah (sesuai referensi)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.94),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.smart_toy_rounded,
                  size: 32,
                  color: AppTheme.primaryGreenDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'SiBot',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isTyping
                            ? const Color(0xFFFFE082)
                            : const Color(0xFFB9F6CA),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isTyping ? 'Sedang mengetik...' : 'Online • Asisten QnA',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.18),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
