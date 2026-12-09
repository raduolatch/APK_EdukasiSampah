import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/chat_service.dart';
import '../widgets/chat_bubble.dart';

class _ChatMessage {
  const _ChatMessage({required this.text, required this.isUser});

  final String text;
  final bool isUser;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const _quickQuestions = [
    'Kertas berminyak masuk mana?',
    'Baterai bekas masuk mana?',
    'Apa contoh sampah organik?',
  ];

  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text: 'Halo! Aku EcoBot. Ada yang ingin kamu tanyakan tentang pemilahan sampah?',
      isUser: false,
    ),
  ];
  bool _isResponding = false;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? suggestion]) async {
    final question = (suggestion ?? _inputController.text).trim();
    if (question.isEmpty || _isResponding) return;

    setState(() {
      _messages.add(_ChatMessage(text: question, isUser: true));
      _inputController.clear();
      _isResponding = true;
    });
    _scrollToBottom();

    try {
      final response = await context.read<ChatService>().answer(question);
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(text: response, isUser: false));
        _isResponding = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          _ChatMessage(
            text: 'Maaf, EcoBot mengalami kendala saat menjawab: $error',
            isUser: false,
          ),
        );
        _isResponding = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.eco_outlined),
            SizedBox(width: 10),
            Text('EcoBot'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final question in _quickQuestions)
                    ActionChip(
                      label: Text(question),
                      onPressed: _isResponding ? null : () => _send(question),
                      backgroundColor: const Color(0xFFE8EFE7),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                itemCount: _messages.length + (_isResponding ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    return const ChatBubble(
                      text: 'EcoBot sedang menyiapkan jawaban…',
                      isUser: false,
                    );
                  }
                  final message = _messages[index];
                  return ChatBubble(
                    text: message.text,
                    isUser: message.isUser,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Tulis pertanyaan…',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Kirim pertanyaan',
                    onPressed: _isResponding ? null : () => _send(),
                    icon: const Icon(Icons.send_rounded),
                    constraints: const BoxConstraints(
                      minHeight: 52,
                      minWidth: 52,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                'EcoBot bisa keliru. Cek aturan setempat.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF5F6C64),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
