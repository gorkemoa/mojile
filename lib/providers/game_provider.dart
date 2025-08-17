import 'package:flutter/foundation.dart';
import '../models/game_state.dart';
import '../models/puzzle.dart';
import '../services/storage_service.dart';
import '../services/puzzle_service.dart';
import '../services/answer_checker_service.dart';

class GameProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final PuzzleService _puzzleService = PuzzleService();
  final AnswerCheckerService _answerCheckerService = AnswerCheckerService();

  GameState _gameState = GameState();
  List<Puzzle> _currentGamePuzzles = [];
  int _currentPuzzleIndex = 0;
  bool _isGameActive = false;
  bool _isHintUsed = false;
  String _currentAnswer = '';
  int _currentGameScore = 0;
  int _currentGameCorrect = 0;

  // Getters
  GameState get gameState => _gameState;
  List<Puzzle> get currentGamePuzzles => _currentGamePuzzles;
  int get currentPuzzleIndex => _currentPuzzleIndex;
  bool get isGameActive => _isGameActive;
  bool get isHintUsed => _isHintUsed;
  String get currentAnswer => _currentAnswer;
  int get currentGameScore => _currentGameScore;
  int get currentGameCorrect => _currentGameCorrect;
  Puzzle? get currentPuzzle => _currentGamePuzzles.isNotEmpty && _currentPuzzleIndex < _currentGamePuzzles.length 
      ? _currentGamePuzzles[_currentPuzzleIndex] 
      : null;

  // Oyun durumunu yükle
  Future<void> loadGameState() async {
    _gameState = await _storageService.loadGameState();
    notifyListeners();
  }

  // Hızlı oyun başlat
  Future<void> startQuickGame() async {
    await _puzzleService.loadPuzzles();
    _currentGamePuzzles = _puzzleService.getRandomPuzzles(10);
    _currentPuzzleIndex = 0;
    _isGameActive = true;
    _isHintUsed = false;
    _currentAnswer = '';
    _currentGameScore = 0;
    _currentGameCorrect = 0;
    notifyListeners();
  }

  // Günlük oyun başlat
  Future<void> startDailyGame() async {
    await _puzzleService.loadPuzzles();
    final today = DateTime.now();
    final daysSinceEpoch = today.difference(DateTime(1970)).inDays;
    
    final dailyPuzzle = _puzzleService.getDailyPuzzle(daysSinceEpoch);
    if (dailyPuzzle != null) {
      _currentGamePuzzles = [dailyPuzzle];
      _currentPuzzleIndex = 0;
      _isGameActive = true;
      _isHintUsed = false;
      _currentAnswer = '';
      _currentGameScore = 0;
      _currentGameCorrect = 0;
      notifyListeners();
    }
  }

  // Cevap güncelle
  void updateAnswer(String answer) {
    _currentAnswer = answer;
    notifyListeners();
  }

  // İpucu kullan
  void useHint() {
    if (!_isHintUsed && currentPuzzle != null) {
      _isHintUsed = true;
      notifyListeners();
    }
  }

  // Cevabı kontrol et
  Future<bool> checkAnswer() async {
    if (currentPuzzle == null || _currentAnswer.trim().isEmpty) return false;

    final isCorrect = _answerCheckerService.checkAnswer(_currentAnswer, currentPuzzle!);
    
    if (isCorrect) {
      await _handleCorrectAnswer();
    }
    
    return isCorrect;
  }

  // Doğru cevap işle
  Future<void> _handleCorrectAnswer() async {
    int points = _isHintUsed ? 7 : 10;
    _currentGameScore += points;
    _currentGameCorrect++;
    
    // Puzzle'ı çözülmüş olarak işaretle
    if (currentPuzzle != null) {
      await _storageService.saveSolvedPuzzle(currentPuzzle!.id);
    }
    
    notifyListeners();
  }

  // Sonraki puzzle'a geç
  void nextPuzzle() {
    if (_currentPuzzleIndex < _currentGamePuzzles.length - 1) {
      _currentPuzzleIndex++;
      _isHintUsed = false;
      _currentAnswer = '';
      notifyListeners();
    } else {
      _endGame();
    }
  }

  // Puzzle'ı pas geç
  void skipPuzzle() {
    nextPuzzle();
  }

  // Oyunu bitir
  Future<void> _endGame() async {
    _isGameActive = false;
    
    // Oyun istatistiklerini güncelle
    _gameState = _gameState.copyWith(
      totalScore: _gameState.totalScore + _currentGameScore,
      correctAnswers: _gameState.correctAnswers + _currentGameCorrect,
      totalGames: _gameState.totalGames + 1,
    );
    
    // Streak'i güncelle
    final today = DateTime.now();
    final lastPlayed = _gameState.lastPlayedDate;
    
    if (lastPlayed != null) {
      final daysDifference = today.difference(lastPlayed).inDays;
      if (daysDifference == 1) {
        // Ardışık gün
        final newStreak = _gameState.currentStreak + 1;
        _gameState = _gameState.copyWith(
          currentStreak: newStreak,
          bestStreak: newStreak > _gameState.bestStreak ? newStreak : _gameState.bestStreak,
        );
      } else if (daysDifference > 1) {
        // Streak kırıldı
        _gameState = _gameState.copyWith(currentStreak: 1);
      }
    } else {
      // İlk oyun
      _gameState = _gameState.copyWith(currentStreak: 1);
    }
    
    _gameState = _gameState.copyWith(lastPlayedDate: today);
    
    // Oyun durumunu kaydet
    await _storageService.saveGameState(_gameState);
    
    notifyListeners();
  }

  // Oyunu sıfırla
  void resetGame() {
    _isGameActive = false;
    _currentGamePuzzles = [];
    _currentPuzzleIndex = 0;
    _isHintUsed = false;
    _currentAnswer = '';
    _currentGameScore = 0;
    _currentGameCorrect = 0;
    notifyListeners();
  }

  // Tüm verileri temizle
  Future<void> clearAllData() async {
    await _storageService.clearAllData();
    _gameState = GameState();
    resetGame();
    notifyListeners();
  }
}
