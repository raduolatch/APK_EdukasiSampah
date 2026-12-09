import 'package:shared_preferences/shared_preferences.dart';

class ScoreStorage {
  static const _highScoreKey = 'pilah_sampah_high_score';

  Future<int> loadHighScore() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getInt(_highScoreKey) ?? 0;
  }

  Future<void> saveHighScore(int score) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_highScoreKey, score);
  }
}
