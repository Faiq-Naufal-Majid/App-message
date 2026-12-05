import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/chat_message.dart';

/// Hasil respons dari backend `abot/index.php`.
class BotApiResponse {
  final String timestamp;
  final String message;
  final String? input;
  final String? response;
  final String? source;

  const BotApiResponse({
    required this.timestamp,
    required this.message,
    this.input,
    this.response,
    this.source,
  });

  factory BotApiResponse.fromJson(Map<String, dynamic> json) {
    return BotApiResponse(
      timestamp: (json['timestamp'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      input: json['input']?.toString(),
      response: json['response']?.toString(),
      source: json['source']?.toString(),
    );
  }
}

/// Exception khusus saat komunikasi dengan API `abot` mengalami kendala.
class BotApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;

  const BotApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  @override
  String toString() => message;
}

/// Service yang bertanggung jawab mengirim pertanyaan ke backend PHP (`abot`).
/// Mendukung mode auto-fallback: jika server lokal tidak aktif dan
/// `fallbackBaseUrl` (STB 24 jam) sudah diisi, request otomatis dialihkan ke STB.
class BotApiService {
  String baseUrl;
  String fallbackBaseUrl;
  String apiKey;
  bool useAutoFallback;
  final http.Client _client;

  BotApiService({
    String? baseUrl,
    String? fallbackBaseUrl,
    this.apiKey = ApiConfig.defaultApiKey,
    this.useAutoFallback = true,
    http.Client? client,
  })  : baseUrl = baseUrl ?? ApiConfig.defaultBaseUrl,
        fallbackBaseUrl = fallbackBaseUrl ?? ApiConfig.fallbackStbUrl,
        _client = client ?? http.Client();

  bool get _hasFallback {
    final fb = fallbackBaseUrl.trim();
    return useAutoFallback && fb.isNotEmpty && fb != baseUrl.trim();
  }

  /// Mengirim teks pesan user via HTTP GET (beserta konteks percakapan singkat)
  /// dan mengembalikan balasan bot.
  Future<BotApiResponse> sendMessage(
    String userInput, {
    List<ChatMessage> history = const [],
  }) async {
    final historyJson = _encodeHistory(history);

    try {
      final timeout = _hasFallback
          ? ApiConfig.localProbeTimeout
          : ApiConfig.requestTimeout;
      return await _requestTo(
        targetBaseUrl: baseUrl,
        userInput: userInput,
        historyJson: historyJson,
        timeout: timeout,
      );
    } on BotApiException catch (e) {
      if (e.isNetworkError && _hasFallback) {
        return await _requestTo(
          targetBaseUrl: fallbackBaseUrl,
          userInput: userInput,
          historyJson: historyJson,
          timeout: ApiConfig.requestTimeout,
        );
      }
      rethrow;
    }
  }

  /// Mengambil maksimal 6 pesan terakhir (non-error) agar Bot AI paham konteks.
  String? _encodeHistory(List<ChatMessage> history) {
    final valid = history.where((m) => !m.isError).toList();
    if (valid.isEmpty) return null;

    final recent =
        valid.length > 6 ? valid.sublist(valid.length - 6) : valid;
    final list = recent
        .map(
          (m) => {
            'role': m.isUser ? 'user' : 'model',
            'text': m.text.length > 250
                ? '${m.text.substring(0, 250)}...'
                : m.text,
          },
        )
        .toList();
    return jsonEncode(list);
  }

  Future<BotApiResponse> _requestTo({
    required String targetBaseUrl,
    required String userInput,
    required Duration timeout,
    String? historyJson,
  }) async {
    final uri = ApiConfig.buildChatUri(
      baseUrl: targetBaseUrl,
      apiKey: apiKey,
      input: userInput,
      historyJson: historyJson,
    );

    final headers = <String, String>{};
    if (uri.host.contains('ngrok')) {
      headers['ngrok-skip-browser-warning'] = 'true';
    }

    try {
      final res = await _client
          .get(uri, headers: headers.isEmpty ? null : headers)
          .timeout(timeout);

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
        isNetworkError: true,
      );
    } on BotApiException {
      rethrow;
    } on FormatException {
      throw const BotApiException(
        'Respons server bukan JSON valid. Cek kembali alamat URL backend abot.',
      );
    } catch (_) {
      throw BotApiException(
        'Tidak dapat terhubung ke $targetBaseUrl.\nPastikan server PHP abot aktif (contoh: php -S 0.0.0.0:8000).',
        isNetworkError: true,
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
