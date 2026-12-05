import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../theme/app_theme.dart';

/// Widget gelembung pesan (chat bubble) untuk bot dan user.
/// - Bot: rata kiri, avatar robot gelap, bubble abu gelap.
/// - User: rata kanan, bubble hijau olive, avatar user gelap.
class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.72;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          mainAxisAlignment:
              isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 11, 14, 8),
                decoration: BoxDecoration(
                  gradient: isUser
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF82BA48),
                            AppTheme.primaryGreen,
                          ],
                        )
                      : null,
                  color: isUser
                      ? null
                      : (message.isError
                          ? AppTheme.errorBg
                          : AppTheme.darkSlate),
                  border: message.isError
                      ? Border.all(
                          color: AppTheme.errorRed.withValues(alpha: 0.35),
                        )
                      : null,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 5),
                    bottomRight: Radius.circular(isUser ? 5 : 18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isUser
                              ? AppTheme.primaryGreenDark
                              : Colors.black)
                          .withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SelectableText.rich(
                        _buildFormattedText(
                          message.text,
                          TextStyle(
                            color: message.isError
                                ? AppTheme.errorRed
                                : Colors.white,
                            fontSize: 14.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isUser && message.source == 'ai') ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryGreen
                                  .withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 10,
                                  color: Color(0xFFC5E8A1),
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'AI',
                                  style: TextStyle(
                                    color: Color(0xFFC5E8A1),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          message.formattedTime,
                          style: TextStyle(
                            color: message.isError
                                ? AppTheme.errorRed.withValues(alpha: 0.7)
                                : Colors.white.withValues(alpha: 0.72),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (isUser) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.done_all_rounded,
                            size: 13,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isUser) ...[
              const SizedBox(width: 8),
              _buildAvatar(isUser: true, isError: false),
            ],
          ],
        ),
      ),
    );
  }

  /// Merapikan markdown sederhana dari balasan AI (`**tebal**`, `*miring*`,
  /// `` `kode` ``, dan bullet `* ` / `- `) agar tampil bersih di bubble chat.
  TextSpan _buildFormattedText(String rawText, TextStyle baseStyle) {
    final cleaned = rawText
        .replaceAll('\r\n', '\n')
        .replaceAllMapped(
          RegExp(r'^[ \t]*[\*\-][ \t]+', multiLine: true),
          (_) => '• ',
        )
        .replaceAllMapped(
          RegExp(r'^#{1,6}[ \t]+(.+)$', multiLine: true),
          (m) => '**${m.group(1)}**',
        );

    final pattern = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|`([^`]+)`');
    final spans = <InlineSpan>[];
    var currentIndex = 0;

    for (final match in pattern.allMatches(cleaned)) {
      if (match.start > currentIndex) {
        spans.add(
          TextSpan(
            text: cleaned.substring(currentIndex, match.start),
            style: baseStyle,
          ),
        );
      }

      if (match.group(1) != null) {
        spans.add(
          TextSpan(
            text: match.group(1),
            style: baseStyle.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else if (match.group(2) != null) {
        spans.add(
          TextSpan(
            text: match.group(2),
            style: baseStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      } else if (match.group(3) != null) {
        spans.add(
          TextSpan(
            text: match.group(3),
            style: baseStyle.copyWith(
              fontFamily: 'monospace',
              fontSize: 13.5,
              backgroundColor: Colors.black.withValues(alpha: 0.22),
            ),
          ),
        );
      }

      currentIndex = match.end;
    }

    if (currentIndex < cleaned.length) {
      spans.add(
        TextSpan(
          text: cleaned.substring(currentIndex),
          style: baseStyle,
        ),
      );
    }

    return TextSpan(style: baseStyle, children: spans);
  }

  Widget _buildAvatar({required bool isUser, required bool isError}) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isError ? AppTheme.errorRed : AppTheme.darkSlateLight,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        isError
            ? Icons.warning_amber_rounded
            : (isUser ? Icons.person_rounded : Icons.smart_toy_rounded),
        color: Colors.white,
        size: 20,
      ),
    );
  }
}
