import 'package:aplikasi_edukasisampah/services/chat_history_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'conversation persists between storage instances and can be cleared',
    () async {
      final storage = ChatHistoryStorage();
      await storage.appendExchange(
        question: 'Baterai bekas masuk mana?',
        answer: 'Tong merah untuk B3.',
      );

      final restored = await ChatHistoryStorage().loadConversation();
      expect(restored, hasLength(2));
      expect(restored.first.text, 'Baterai bekas masuk mana?');
      expect(restored.first.isUser, isTrue);
      expect(restored.last.text, 'Tong merah untuk B3.');
      expect(restored.last.isUser, isFalse);

      await storage.clear();
      expect(await storage.loadConversation(), isEmpty);
    },
  );
}
