import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:app_message/config/api_config.dart';
import 'package:app_message/screens/chat_screen.dart';
import 'package:app_message/services/bot_api_service.dart';
import 'package:app_message/theme/app_theme.dart';

void main() {
  group('ApiConfig & BotApiService', () {
    test('buildChatUri membentuk URL dengan query key dan input', () {
      final uri = ApiConfig.buildChatUri(
        baseUrl: 'http://localhost:8000',
        apiKey: 'qna-st407',
        input: 'halo apa kabar',
      );

      expect(uri.path, '/index.php');
      expect(uri.queryParameters['key'], 'qna-st407');
      expect(uri.queryParameters['input'], 'halo apa kabar');
    });

    test('sendMessage mem-parsing respons JSON 200 OK dari abot', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.queryParameters['key'], 'qna-st407');
        expect(request.url.queryParameters['input'], 'halo');

        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-02 12:30:00',
            'message': 'OK',
            'input': 'halo',
            'response': 'Halo! Ada yang bisa aku bantu?',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = BotApiService(
        baseUrl: 'http://localhost:8000',
        client: mockClient,
      );

      final result = await service.sendMessage('halo');
      expect(result.message, 'OK');
      expect(result.response, 'Halo! Ada yang bisa aku bantu?');
    });

    test('sendMessage otomatis fallback ke STB saat server lokal gagal',
        () async {
      final mockClient = MockClient((request) async {
        if (request.url.host == 'localhost') {
          throw Exception('Connection refused');
        }
        expect(request.url.host, 'stb.example.com');
        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-05 00:15:00',
            'message': 'OK',
            'input': 'apa itu flutter',
            'response': 'Flutter adalah framework UI dari Google.',
            'source': 'ai',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = BotApiService(
        baseUrl: 'http://localhost:8000',
        fallbackBaseUrl: 'https://stb.example.com',
        client: mockClient,
      );

      final result = await service.sendMessage('apa itu flutter');
      expect(result.response, 'Flutter adalah framework UI dari Google.');
      expect(result.source, 'ai');
    });
  });

  group('ChatScreen UI', () {
    testWidgets('menampilkan sapaan awal dan mengirim pesan ke SiBot',
        (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-02 12:31:00',
            'message': 'OK',
            'input': request.url.queryParameters['input'],
            'response': 'Tentu, apa yang bisa aku bantu?',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = BotApiService(
        baseUrl: 'http://localhost:8000',
        client: mockClient,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ChatScreen(apiService: service),
        ),
      );
      await tester.pumpAndSettle();

      // Header dan pesan pembuka tampil sesuai referensi
      expect(find.text('SiBot'), findsOneWidget);
      expect(find.text('Halo, ada yang bisa saya bantu?'), findsOneWidget);

      // User mengetik dan mengirim pesan
      await tester.enterText(find.byType(TextField), 'tolong bantu aku');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text('tolong bantu aku'), findsOneWidget);
      expect(find.text('Tentu, apa yang bisa aku bantu?'), findsOneWidget);
    });
  });
}
