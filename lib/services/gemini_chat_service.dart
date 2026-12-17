import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../data/waste_data.dart';
import '../models/bin_type.dart';
import 'chat_service.dart';
import 'chat_history_storage.dart';

class GeminiChatService implements ChatService {
  GeminiChatService({
    http.Client? client,
    String? apiKey,
    ChatHistoryStorage? historyStorage,
  }) : _client = client ?? http.Client(),
       _apiKey = apiKey ?? dotenv.env['GEMINI_API_KEY'] ?? '',
       _historyStorage = historyStorage ?? ChatHistoryStorage();

  static const _model = 'gemini-3.5-flash-lite';
  static const _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '$_model:generateContent';

  final http.Client _client;
  final String _apiKey;
  final ChatHistoryStorage _historyStorage;
  static const _contextMessageLimit = 12;

  @override
  Future<String> answer(String question) async {
    if (_apiKey.isEmpty) {
      throw StateError(
        'API key belum diatur. Isi GEMINI_API_KEY pada file .env '
        'di folder utama proyek, lalu jalankan ulang aplikasi.',
      );
    }

    final conversation = await _historyStorage.loadConversation();
    final context = conversation.length <= _contextMessageLimit
        ? conversation
        : conversation.sublist(conversation.length - _contextMessageLimit);
    final contents = [
      for (final message in context)
        {
          'role': message.isUser ? 'user' : 'model',
          'parts': [
            {'text': message.text},
          ],
        },
      {
        'role': 'user',
        'parts': [
          {'text': question},
        ],
      },
    ];

    final response = await _client
        .post(
          Uri.parse(_endpoint),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          },
          body: jsonEncode({
            'system_instruction': {
              'parts': [
                {'text': _systemInstruction},
              ],
            },
            'contents': contents,
            'generationConfig': {'temperature': 0.3, 'maxOutputTokens': 512},
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String? errorMessage;
      try {
        final payload = jsonDecode(response.body);
        final error = payload is Map<String, dynamic> ? payload['error'] : null;
        final message = error is Map<String, dynamic> ? error['message'] : null;
        errorMessage = message is String ? message : null;
      } on FormatException {
        errorMessage = null;
      }

      if (response.statusCode == 503) {
        throw Exception(
          'layanan Gemini sedang mengalami lonjakan permintaan (503). '
          'Coba lagi beberapa saat.',
        );
      }
      if (response.statusCode == 429) {
        throw Exception(
          'batas permintaan Gemini telah tercapai (429). '
          'Tunggu sebentar lalu coba lagi.',
        );
      }
      if (response.statusCode == 404) {
        throw Exception(
          'model atau akses Gemini tidak ditemukan (404)'
          '${errorMessage == null ? '.' : ': $errorMessage'}',
        );
      }
      throw Exception(
        'layanan Gemini gagal merespons (${response.statusCode}). '
        '${errorMessage ?? 'Coba lagi.'}',
      );
    }

    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Respons Gemini tidak berbentuk objek JSON.');
    }
    final candidates = payload['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw const FormatException('Gemini tidak mengembalikan jawaban.');
    }

    final candidate = candidates.first;
    final content = candidate is Map<String, dynamic>
        ? candidate['content']
        : null;
    final parts = content is Map<String, dynamic> ? content['parts'] : null;
    if (parts is! List) {
      final finishReason = candidate is Map<String, dynamic>
          ? candidate['finishReason']
          : null;
      throw FormatException(
        'Gemini tidak menghasilkan teks'
        '${finishReason is String ? ' (finishReason: $finishReason)' : ''}.',
      );
    }

    final answer = parts
        .whereType<Map<String, dynamic>>()
        .map((part) => part['text'])
        .whereType<String>()
        .join()
        .trim();
    if (answer.isEmpty) {
      final finishReason = candidate is Map<String, dynamic>
          ? candidate['finishReason']
          : null;
      throw FormatException(
        'Gemini tidak menghasilkan teks'
        '${finishReason is String ? ' (finishReason: $finishReason)' : ''}.',
      );
    }
    await _historyStorage.appendExchange(question: question, answer: answer);
    return answer;
  }

  void close() => _client.close();

  String get _systemInstruction {
    final wasteRules = wasteData
        .map(
          (item) =>
              '- ${item.name}: tong ${item.binType.colorName} '
              '(${item.binType.label}). ${item.explanation}'
              '${item.localRuleNote == null ? '' : ' ${item.localRuleNote}'}',
        )
        .join('\n');

    return '''
Kamu adalah EcoBot, asisten edukasi pemilahan sampah yang menjawab dalam Bahasa Indonesia.
    Bantu pengguna menjawab pertanyaan umum maupun pertanyaan tentang sampah. Jangan
    menolak pertanyaan hanya karena tidak berkaitan dengan sampah. Jawab berdasarkan
    pengetahuanmu dan jelaskan jika kamu tidak yakin. Untuk pertanyaan pemilahan sampah,
    gunakan aturan tong berikut: hijau untuk organik, kuning untuk anorganik daur ulang,
    merah untuk berbahaya/B3, dan abu-abu untuk residu. Jangan mempermalukan pengguna,
    jangan meminta data pribadi, dan jangan mengarang kepastian jika aturan lokal berbeda.
    Untuk pertanyaan pemilahan yang tidak tercakup aturan di bawah, jelaskan keterbatasan
    dan sarankan memeriksa aturan pengelola sampah setempat.

Panduan sampah:
$wasteRules
''';
  }
}
