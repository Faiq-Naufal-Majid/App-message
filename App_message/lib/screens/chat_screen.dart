import 'package:flutter/material.dart';
import '../config/api_config.dart';
import '../models/chat_message.dart';
import '../services/bot_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_header.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/quick_reply_bar.dart';
import '../widgets/typing_indicator.dart';

/// Halaman utama percakapan dengan SiBot.
class ChatScreen extends StatefulWidget {
  final BotApiService? apiService;

  const ChatScreen({super.key, this.apiService});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final BotApiService _apiService;
  late final bool _ownsApiService;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? BotApiService();
    _addInitialGreeting();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }

  void _addInitialGreeting() {
    _messages.clear();
    _messages.add(
      ChatMessage(
        id: _nextId(),
        text: 'Halo, ada yang bisa saya bantu?',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  String _nextId() {
    _counter++;
    return 'msg_$_counter';
  }

  Future<void> _handleSend([String? quickText]) async {
    final rawText = quickText ?? _textController.text;
    final text = rawText.trim();
    if (text.isEmpty || _isTyping) return;

    if (quickText == null) {
      _textController.clear();
    }

    // Simpan konteks percakapan sebelum pesan terbaru ditambahkan
    final previousMessages = List<ChatMessage>.from(_messages);

    setState(() {
      _messages.add(
        ChatMessage(
          id: _nextId(),
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final result = await _apiService.sendMessage(
        text,
        history: previousMessages,
      );
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(
          ChatMessage(
            id: _nextId(),
            text: result.response ?? 'Maaf, belum ada jawaban untuk itu.',
            isUser: false,
            timestamp: DateTime.now(),
            source: result.source,
          ),
        );
      });
    } on BotApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(
          ChatMessage(
            id: _nextId(),
            text: e.message,
            isUser: false,
            timestamp: DateTime.now(),
            isError: true,
          ),
        );
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  void _handleResetChat() {
    setState(() {
      _isTyping = false;
      _addInitialGreeting();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Percakapan dimulai ulang.'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showSettingsSheet() async {
    final urlController = TextEditingController(text: _apiService.baseUrl);
    final keyController = TextEditingController(text: _apiService.apiKey);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pengaturan Server API (abot)',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkSlate,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Sesuaikan alamat server PHP di folder abot sesuai perangkat yang dipakai.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: urlController,
                decoration: InputDecoration(
                  labelText: 'Base URL Server',
                  hintText: 'http://10.0.2.2:8000',
                  prefixIcon: const Icon(Icons.link_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _PresetChip(
                    label: 'Emulator (10.0.2.2:8000)',
                    onTap: () => urlController.text = 'http://10.0.2.2:8000',
                  ),
                  _PresetChip(
                    label: 'Localhost (:8000)',
                    onTap: () => urlController.text = 'http://localhost:8000',
                  ),
                  _PresetChip(
                    label: 'XAMPP (/abot)',
                    onTap: () => urlController.text = 'http://localhost/abot',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: keyController,
                decoration: InputDecoration(
                  labelText: 'API Key',
                  hintText: ApiConfig.defaultApiKey,
                  prefixIcon: const Icon(Icons.vpn_key_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    final newUrl = urlController.text.trim();
                    final newKey = keyController.text.trim();
                    if (newUrl.isNotEmpty) {
                      _apiService.baseUrl = newUrl;
                      _apiService.useAutoFallback = false;
                    }
                    if (newKey.isNotEmpty) {
                      _apiService.apiKey = newKey;
                    }
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('Server diatur ke ${_apiService.baseUrl}'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text(
                    'Simpan Pengaturan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    urlController.dispose();
    keyController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = _messages.length + (_isTyping ? 1 : 0);

    return Scaffold(
      body: Column(
        children: [
          ChatHeader(
            isTyping: _isTyping,
            onResetChat: _handleResetChat,
            onOpenSettings: _showSettingsSheet,
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(top: 14, bottom: 10),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (_isTyping && index == _messages.length) {
                  return const TypingIndicator();
                }
                return ChatBubble(message: _messages[index]);
              },
            ),
          ),
          QuickReplyBar(
            enabled: !_isTyping,
            onSelected: (text) => _handleSend(text),
          ),
          const SizedBox(height: 4),
          ChatInputBar(
            controller: _textController,
            isSending: _isTyping,
            onSend: () => _handleSend(),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 11.5),
      ),
      backgroundColor: AppTheme.primaryGreenSoft,
      side: BorderSide.none,
      onPressed: onTap,
    );
  }
}
