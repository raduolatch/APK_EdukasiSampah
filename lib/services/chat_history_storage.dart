import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ChatMessage {
  const ChatMessage({required this.text, required this.isUser});

  final String text;
  final bool isUser;

  Map<String, Object> toJson() => {'text': text, 'isUser': isUser};
}

class ChatHistoryStorage {
  static const _historyKey = 'pilah_sampah_chat_history';

  Future<List<ChatMessage>> loadConversation() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_historyKey);
    if (encoded == null || encoded.isEmpty) return [];

    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw const FormatException('Format riwayat chat tidak valid.');
    }

    return decoded
        .map((entry) {
          if (entry is! Map<String, dynamic> ||
              entry['text'] is! String ||
              entry['isUser'] is! bool) {
            throw const FormatException('Pesan pada riwayat chat tidak valid.');
          }
          return ChatMessage(
            text: entry['text'] as String,
            isUser: entry['isUser'] as bool,
          );
        })
        .toList(growable: false);
  }

  Future<void> appendExchange({
    required String question,
    required String answer,
  }) async {
    final conversation = (await loadConversation()).toList();
    conversation
      ..add(ChatMessage(text: question, isUser: true))
      ..add(ChatMessage(text: answer, isUser: false));
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _historyKey,
      jsonEncode(conversation.map((message) => message.toJson()).toList()),
    );
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_historyKey);
  }
}
