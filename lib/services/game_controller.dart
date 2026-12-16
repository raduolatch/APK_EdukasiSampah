import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/waste_data.dart';
import '../models/bin_type.dart';
import '../models/waste_item.dart';
import 'score_storage.dart';

class GameController extends ChangeNotifier {
  GameController({required ScoreStorage scoreStorage, Random? random})
    : _scoreStorage = scoreStorage,
      _random = random ?? Random();

  final ScoreStorage _scoreStorage;
  final Random _random;

  List<WasteItem> _roundItems = [];
  Set<String> _previousRoundIds = {};
  final Map<String, int> _wrongAttempts = {};
  int _currentIndex = 0;
  int _score = 0;
  int _highScore = 0;
  int _correctCount = 0;
  BinType? _wrongBin;
  bool _feedbackVisible = false;
  bool _lastAnswerCorrect = false;
  bool _retryUsed = false;
  bool _isFinished = false;

  List<WasteItem> get roundItems => List.unmodifiable(_roundItems);
  int get currentIndex => _currentIndex;
  int get score => _score;
  int get highScore => _highScore;
  int get correctCount => _correctCount;
  int get totalItems => 10;
  int get progress => _roundItems.isEmpty ? 0 : _currentIndex + 1;
  WasteItem? get currentItem =>
      _roundItems.isEmpty || _isFinished ? null : _roundItems[_currentIndex];
  BinType? get wrongBin => _wrongBin;
  bool get feedbackVisible => _feedbackVisible;
  bool get lastAnswerCorrect => _lastAnswerCorrect;
  bool get canRetry => _feedbackVisible && !_lastAnswerCorrect && !_retryUsed;
  bool get canContinue =>
      _feedbackVisible && (_lastAnswerCorrect || _retryUsed);
  bool get isFinished => _isFinished;
  Map<String, int> get wrongAttempts => Map.unmodifiable(_wrongAttempts);

  WasteItem? get mostMistakenItem {
    if (_wrongAttempts.isEmpty) return null;
    final id = _wrongAttempts.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    ).key;
    return wasteData.firstWhere((item) => item.id == id);
  }

  int get mostMistakenCount {
    final item = mostMistakenItem;
    return item == null ? 0 : _wrongAttempts[item.id] ?? 0;
  }

  Future<void> loadHighScore() async {
    _highScore = await _scoreStorage.loadHighScore();
    notifyListeners();
  }

  void startNewGame() {
    final unseenFromLastRound = wasteData
        .where((item) => !_previousRoundIds.contains(item.id))
        .toList();
    final shuffled = unseenFromLastRound.length >= totalItems
        ? unseenFromLastRound
        : List<WasteItem>.of(wasteData);
    shuffled.shuffle(_random);
    _roundItems = shuffled.take(totalItems).toList(growable: false);
    _previousRoundIds = _roundItems.map((item) => item.id).toSet();
    _currentIndex = 0;
    _score = 0;
    _correctCount = 0;
    _wrongAttempts.clear();
    _wrongBin = null;
    _feedbackVisible = false;
    _lastAnswerCorrect = false;
    _retryUsed = false;
    _isFinished = false;
    notifyListeners();
  }

  void submitAnswer(BinType chosenBin) {
    final item = currentItem;
    if (item == null || _feedbackVisible) return;

    _feedbackVisible = true;
    _lastAnswerCorrect = chosenBin == item.binType;
    if (_lastAnswerCorrect) {
      _score += _retryUsed ? 5 : 10;
      _correctCount++;
      _wrongBin = null;
    } else {
      _wrongAttempts.update(item.id, (count) => count + 1, ifAbsent: () => 1);
      _wrongBin = chosenBin;
    }
    notifyListeners();
  }

  void tryAgain() {
    if (!canRetry) return;
    _retryUsed = true;
    _feedbackVisible = false;
    _wrongBin = null;
    notifyListeners();
  }

  Future<bool> continueGame() async {
    if (!canContinue) return false;

    _feedbackVisible = false;
    _wrongBin = null;
    if (_currentIndex == _roundItems.length - 1) {
      _isFinished = true;
      if (_score > _highScore) {
        await _scoreStorage.saveHighScore(_score);
        _highScore = _score;
      }
      notifyListeners();
      return true;
    }

    _currentIndex++;
    _retryUsed = false;
    notifyListeners();
    return false;
  }
}
