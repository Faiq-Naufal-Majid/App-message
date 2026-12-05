/// Model data untuk satu item pesan di dalam percakapan.
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isError;
  final String? source;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isError = false,
    this.source,
  });

  /// Format waktu bergaya 12 jam (contoh: `12.30 PM`) mengikuti referensi UI.
  String get formattedTime {
    final hour12 = timestamp.hour % 12 == 0 ? 12 : timestamp.hour % 12;
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final period = timestamp.hour >= 12 ? 'PM' : 'AM';
    return '$hour12.$minute $period';
  }
}
