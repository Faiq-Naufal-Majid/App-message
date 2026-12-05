import 'package:flutter/foundation.dart';

/// Konfigurasi koneksi ke backend API di folder `abot`.
class ApiConfig {
  /// API key default sesuai yang ada di `abot/index.php`.
  static const String defaultApiKey = 'qna-st407';

  /// Timeout request HTTP (20 detik agar cukup untuk respons Bot AI di STB).
  static const Duration requestTimeout = Duration(seconds: 20);

  /// Timeout cepat untuk cek server lokal sebelum otomatis pindah ke STB.
  static const Duration localProbeTimeout = Duration(seconds: 2);

  /// URL publik server STB 24 jam sebagai fallback otomatis ketika server lokal
  /// tidak sedang dijalankan.
  /// Contoh: 'https://sibot.domainkamu.com' atau 'https://xxx.ngrok-free.app'
  /// Kosongkan ('') jika belum menggunakan STB publik.
  static const String fallbackStbUrl =
      'https://recess-consensus-blah.ngrok-free.dev';

  /// Base URL default menyesuaikan platform yang dijalankan:
  /// - Android Emulator mengakses localhost komputer host lewat `10.0.2.2`
  /// - Web / Desktop / iOS Simulator bisa langsung menggunakan `localhost`
  static String get defaultBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  /// Membentuk URI lengkap ke `index.php` dengan query parameter `key`, `input`,
  /// serta opsional `history` (konteks percakapan singkat untuk Bot AI).
  static Uri buildChatUri({
    required String baseUrl,
    required String apiKey,
    required String input,
    String? historyJson,
  }) {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final endpoint =
        trimmed.endsWith('.php') ? trimmed : '$trimmed/index.php';

    final params = <String, String>{
      'key': apiKey.trim(),
      'input': input,
    };
    if (historyJson != null && historyJson.isNotEmpty) {
      params['history'] = historyJson;
    }

    return Uri.parse(endpoint).replace(queryParameters: params);
  }
}
