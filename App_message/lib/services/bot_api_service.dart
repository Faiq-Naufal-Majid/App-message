import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// Hasil respons dari backend `abot/index.php`.
class BotApiResponse {
  final String timestamp;
  final String message;
  final String? input;
  final String? response;

  const BotApiResponse({
    required this.timestamp,
    required this.message,
    this.input,
    this.response,
  });

  factory BotApiResponse.fromJson(Map<String, dynamic> json) {
    return BotApiResponse(
      timestamp: (json['timestamp'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      input: json['input']?.toString(),
      response: json['response']?.toString(),
    );
  }
}

/// Exception khusus saat komunikasi dengan API `abot` mengalami kendala.
class BotApiException implements Exception {
  final String message;
  final int? statusCode;

  const BotApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Service yang bertanggung jawab mengirim pertanyaan ke backend PHP (`abot`).
class BotApiService {
  String baseUrl;
  String apiKey;
  final http.Client _client;

  BotApiService({
    String? baseUrl,
    this.apiKey = ApiConfig.defaultApiKey,
    http.Client? client,
  })  : baseUrl = baseUrl ?? ApiConfig.defaultBaseUrl,
        _client = client ?? http.Client();

  /// Mengirim teks pesan user via HTTP GET dan mengembalikan balasan bot.
  Future<BotApiResponse> sendMessage(String userInput) async {
    final uri = ApiConfig.buildChatUri(
      baseUrl: baseUrl,
      apiKey: apiKey,
      input: userInput,
    );

    try {
      final res = await _client.get(uri).timeout(ApiConfig.requestTimeout);

      final dynamic decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const BotApiException('Format respons server tidak valid.');
      }

      final parsed = BotApiResponse.fromJson(decoded);

      if (res.statusCode == 200 &&
          parsed.message == 'OK' &&
          parsed.response != null) {
        return parsed;
      }

      throw BotApiException(
        parsed.message.isNotEmpty
            ? parsed.message
            : 'Server mengembalikan status ${res.statusCode}.',
        statusCode: res.statusCode,
      );
    } on TimeoutException {
      throw const BotApiException(
        'Koneksi ke server timeout. Pastikan server PHP di folder abot sedang berjalan.',
      );
    } on BotApiException {
      rethrow;
    } on FormatException {
      throw const BotApiException(
        'Respons server bukan JSON valid. Cek kembali alamat URL backend abot.',
      );
    } catch (_) {
      throw BotApiException(
        'Tidak dapat terhubung ke $baseUrl.\nPastikan server PHP abot aktif (contoh: php -S 0.0.0.0:8000).',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
