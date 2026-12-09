import 'package:aplikasi_edukasisampah/services/rule_based_chat_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final service = RuleBasedChatService();

  test('answers a specific confusing waste question', () async {
    final answer = await service.answer('Kertas berminyak masuk mana?');

    expect(answer, contains('tong Abu-abu'));
    expect(answer, contains('aturan setempat'));
  });

  test('keeps the bot within the waste-sorting topic', () async {
    final answer = await service.answer('Bagaimana cuaca hari ini?');

    expect(answer, contains('hanya membahas pemilahan sampah'));
    expect(answer, contains('Baterai bekas'));
  });
}
