import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_state.dart';

class StorageService {
  static const String _gameStateKey = 'game_state';
  static const String _solvedPuzzlesKey = 'solved_puzzles';
  static const String _lastPlayedDateKey = 'last_played_date';
  static const String _currentStreakKey = 'current_streak';
  static const String _bestStreakKey = 'best_streak';
  static const String _totalScoreKey = 'total_score';
  static const String _correctAnswersKey = 'correct_answers';
  static const String _totalGamesKey = 'total_games';

  Future<void> saveGameState(GameState gameState) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString(_gameStateKey, jsonEncode(gameState.toJson()));
  }

  Future<GameState> loadGameState() async {
    final prefs = await SharedPreferences.getInstance();
    
    final String? gameStateJson = prefs.getString(_gameStateKey);
    if (gameStateJson != null) {
      try {
        final Map<String, dynamic> jsonData = jsonDecode(gameStateJson);
        return GameState.fromJson(jsonData);
      } catch (e) {
        // JSON parse hatası durumunda varsayılan değerleri döndür
        return GameState();
      }
    }
    
    return GameState();
  }

  Future<void> saveSolvedPuzzle(String puzzleId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> solvedPuzzles = await getSolvedPuzzleIds();
    
    if (!solvedPuzzles.contains(puzzleId)) {
      solvedPuzzles.add(puzzleId);
      await prefs.setStringList(_solvedPuzzlesKey, solvedPuzzles);
    }
  }

  Future<List<String>> getSolvedPuzzleIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_solvedPuzzlesKey) ?? [];
  }

  Future<void> updateScore(int additionalScore) async {
    final prefs = await SharedPreferences.getInstance();
    final int currentScore = prefs.getInt(_totalScoreKey) ?? 0;
    await prefs.setInt(_totalScoreKey, currentScore + additionalScore);
  }

  Future<void> updateCorrectAnswers(int additionalCorrect) async {
    final prefs = await SharedPreferences.getInstance();
    final int currentCorrect = prefs.getInt(_correctAnswersKey) ?? 0;
    await prefs.setInt(_correctAnswersKey, currentCorrect + additionalCorrect);
  }

  Future<void> updateTotalGames(int additionalGames) async {
    final prefs = await SharedPreferences.getInstance();
    final int currentGames = prefs.getInt(_totalGamesKey) ?? 0;
    await prefs.setInt(_totalGamesKey, currentGames + additionalGames);
  }

  Future<void> updateStreak(int newStreak) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentStreakKey, newStreak);
    
    final int bestStreak = prefs.getInt(_bestStreakKey) ?? 0;
    if (newStreak > bestStreak) {
      await prefs.setInt(_bestStreakKey, newStreak);
    }
  }

  Future<void> updateLastPlayedDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastPlayedDateKey, date.millisecondsSinceEpoch);
  }

  Future<DateTime?> getLastPlayedDate() async {
    final prefs = await SharedPreferences.getInstance();
    final int? timestamp = prefs.getInt(_lastPlayedDateKey);
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }

  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
