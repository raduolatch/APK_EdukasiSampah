import 'dart:math';

import 'package:aplikasi_edukasisampah/models/bin_type.dart';
import 'package:aplikasi_edukasisampah/services/game_controller.dart';
import 'package:aplikasi_edukasisampah/services/score_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('correct answer after one retry earns half points', () async {
    final game = GameController(scoreStorage: ScoreStorage())..startNewGame();
    final item = game.currentItem!;
    final wrongBin = BinType.values.firstWhere((bin) => bin != item.binType);

    game.submitAnswer(wrongBin);
    expect(game.currentItem, same(item));
    expect(game.score, 0);
    expect(game.wrongBin, wrongBin);
    expect(game.canRetry, isTrue);

    game.tryAgain();
    expect(game.feedbackVisible, isFalse);
    game.submitAnswer(item.binType);
    expect(game.score, 5);
    expect(game.correctCount, 1);
    expect(game.canContinue, isTrue);
    game.dispose();
  });

  test(
    'second wrong answer reveals a resolved question without points',
    () async {
      final game = GameController(scoreStorage: ScoreStorage())..startNewGame();
      final item = game.currentItem!;
      final wrongBin = BinType.values.firstWhere((bin) => bin != item.binType);

      game.submitAnswer(wrongBin);
      game.tryAgain();
      game.submitAnswer(wrongBin);

      expect(game.score, 0);
      expect(game.correctCount, 0);
      expect(game.canRetry, isFalse);
      expect(game.canContinue, isTrue);
      expect(game.currentItem, same(item));

      await game.continueGame();
      expect(game.currentIndex, 1);
      game.dispose();
    },
  );

  test('game selects ten unique items and stores the high score', () async {
    final game = GameController(scoreStorage: ScoreStorage())..startNewGame();
    expect(game.roundItems, hasLength(10));
    expect(game.roundItems.map((item) => item.id).toSet(), hasLength(10));

    var completed = false;
    for (var index = 0; index < 10; index++) {
      game.submitAnswer(game.currentItem!.binType);
      completed = await game.continueGame();
    }

    expect(completed, isTrue);
    expect(game.correctCount, 10);
    expect(game.score, 100);
    expect(await ScoreStorage().loadHighScore(), 100);
    game.dispose();
  });

  test('consecutive rounds do not repeat any waste items', () {
    final game = GameController(
      scoreStorage: ScoreStorage(),
      random: Random(7),
    );
    game.startNewGame();
    final firstRoundIds = game.roundItems.map((item) => item.id).toSet();

    game.startNewGame();
    final secondRoundIds = game.roundItems.map((item) => item.id).toSet();

    expect(firstRoundIds.intersection(secondRoundIds), isEmpty);
    game.dispose();
  });
}
