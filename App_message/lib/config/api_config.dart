import 'package:flutter/foundation.dart';

/// Konfigurasi koneksi ke backend API di folder `abot`.
class ApiConfig {
  /// API key default sesuai yang ada di `abot/index.php`.
  static const String defaultApiKey = 'qna-st407';

  /// Timeout request HTTP agar aplikasi tidak menggantung jika server mati.
  static const Duration requestTimeout = Duration(seconds: 10);

  /// Base URL default menyesuaikan platform yang dijalankan:
  /// - Android Emulator mengakses localhost komputer host lewat `10.0.2.2`
  /// - Web / Desktop / iOS Simulator bisa langsung menggunakan `localhost`
  static String get defaultBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  /// Membentuk URI lengkap ke `index.php` dengan query parameter `key` dan `input`.
  static Uri buildChatUri({
    required String baseUrl,
    required String apiKey,
    required String input,
  }) {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final endpoint =
        trimmed.endsWith('.php') ? trimmed : '$trimmed/index.php';

    return Uri.parse(endpoint).replace(
      queryParameters: {
        'key': apiKey.trim(),
        'input': input,
      },
    );
  }
}
