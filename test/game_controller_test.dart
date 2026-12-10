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

  test('wrong answer keeps the item and retry can score it', () async {
    final game = GameController(scoreStorage: ScoreStorage())..startNewGame();
    final item = game.currentItem!;
    final wrongBin = BinType.values.firstWhere((bin) => bin != item.binType);

    game.submitAnswer(wrongBin);
    expect(game.currentItem, same(item));
    expect(game.score, 0);
    expect(game.wrongBin, wrongBin);

    game.tryAgain();
    expect(game.feedbackVisible, isFalse);
    game.submitAnswer(item.binType);
    expect(game.score, 10);
    expect(game.correctCount, 1);
    game.dispose();
  });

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
