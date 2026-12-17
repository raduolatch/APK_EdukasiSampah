import 'package:aplikasi_edukasisampah/services/gemini_chat_service.dart';
import 'package:aplikasi_edukasisampah/services/chat_history_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'Gemini service sends the key in a header and parses its answer',
    () async {
      var sawKeyHeader = false;
      var requestedCurrentModel = false;
      var sentInvalidThinkingConfiguration = false;
      var sentGeneralQuestionInstruction = false;
      final client = MockClient((request) async {
        sawKeyHeader = request.headers['x-goog-api-key'] == 'test-key';
        requestedCurrentModel = request.url.path.endsWith(
          '/models/gemini-3.5-flash-lite:generateContent',
        );
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final systemInstruction =
            body['system_instruction'] as Map<String, dynamic>;
        final instructionParts = systemInstruction['parts'] as List<dynamic>;
        final instructionText =
            (instructionParts.first as Map<String, dynamic>)['text'] as String;
        sentGeneralQuestionInstruction = instructionText.contains(
          'pertanyaan umum maupun pertanyaan tentang sampah',
        );
        final generationConfig =
            body['generationConfig'] as Map<String, dynamic>;
        sentInvalidThinkingConfiguration = generationConfig.containsKey(
          'thinkingConfig',
        );
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'Baterai masuk tong merah.'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      });
      final gemini = GeminiChatService(
        client: client,
        apiKey: 'test-key',
        historyStorage: ChatHistoryStorage(),
      );

      expect(
        await gemini.answer('Baterai masuk tong mana?'),
        contains('merah'),
      );
      expect(sawKeyHeader, isTrue);
      expect(requestedCurrentModel, isTrue);
      expect(sentInvalidThinkingConfiguration, isFalse);
      expect(sentGeneralQuestionInstruction, isTrue);
      gemini.close();
    },
  );

  test(
    'Gemini service reports a missing key before making a request',
    () async {
      final gemini = GeminiChatService(
        client: MockClient((_) async => http.Response('', 500)),
        apiKey: '',
        historyStorage: ChatHistoryStorage(),
      );

      await expectLater(
        gemini.answer('Bagaimana memilah sampah?'),
        throwsA(isA<StateError>()),
      );
      gemini.close();
    },
  );

  test('Gemini service explains a temporary 503 response', () async {
    final gemini = GeminiChatService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {
              'message': 'This model is currently experiencing high demand.',
            },
          }),
          503,
        ),
      ),
      apiKey: 'test-key',
      historyStorage: ChatHistoryStorage(),
    );

    await expectLater(
      gemini.answer('Baterai masuk tong mana?'),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'message',
          contains('(503)'),
        ),
      ),
    );
    gemini.close();
  });

  test(
    'Gemini service includes the API explanation for a 404 response',
    () async {
      final gemini = GeminiChatService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {'message': 'API key not valid.'},
            }),
            404,
          ),
        ),
        apiKey: 'test-key',
        historyStorage: ChatHistoryStorage(),
      );

      await expectLater(
        gemini.answer('Halo'),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('API key not valid.'),
          ),
        ),
      );
      gemini.close();
    },
  );

  test('saved conversation is sent to Gemini on the next question', () async {
    final requestBodies = <Map<String, dynamic>>[];
    final storage = ChatHistoryStorage();
    MockClient createClient() => MockClient((request) async {
      requestBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
      return http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'Boleh, bersihkan botolnya.'},
                ],
              },
            },
          ],
        }),
        200,
      );
    });

    final firstSession = GeminiChatService(
      client: createClient(),
      apiKey: 'test-key',
      historyStorage: storage,
    );
    await firstSession.answer('Botol plastik masuk tong mana?');
    firstSession.close();

    final reopenedSession = GeminiChatService(
      client: createClient(),
      apiKey: 'test-key',
      historyStorage: storage,
    );
    await reopenedSession.answer('Perlu dibersihkan dulu?');
    reopenedSession.close();

    final contents = requestBodies[1]['contents'] as List<dynamic>;
    expect(contents, hasLength(3));
    expect((contents.first as Map<String, dynamic>)['role'], 'user');
    expect(
      ((contents.first as Map<String, dynamic>)['parts'] as List).first['text'],
      'Botol plastik masuk tong mana?',
    );
    expect((contents.last as Map<String, dynamic>)['role'], 'user');
  });
}
