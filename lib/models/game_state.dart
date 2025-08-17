class GameState {
  final int totalScore;
  final int correctAnswers;
  final int totalGames;
  final int currentStreak;
  final int bestStreak;
  final List<String> solvedPuzzleIds;
  final DateTime? lastPlayedDate;

  GameState({
    this.totalScore = 0,
    this.correctAnswers = 0,
    this.totalGames = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.solvedPuzzleIds = const [],
    this.lastPlayedDate,
  });

  GameState copyWith({
    int? totalScore,
    int? correctAnswers,
    int? totalGames,
    int? currentStreak,
    int? bestStreak,
    List<String>? solvedPuzzleIds,
    DateTime? lastPlayedDate,
  }) {
    return GameState(
      totalScore: totalScore ?? this.totalScore,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      totalGames: totalGames ?? this.totalGames,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      solvedPuzzleIds: solvedPuzzleIds ?? this.solvedPuzzleIds,
      lastPlayedDate: lastPlayedDate ?? this.lastPlayedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalScore': totalScore,
      'correctAnswers': correctAnswers,
      'totalGames': totalGames,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'solvedPuzzleIds': solvedPuzzleIds,
      'lastPlayedDate': lastPlayedDate?.millisecondsSinceEpoch,
    };
  }

  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      totalScore: json['totalScore'] ?? 0,
      correctAnswers: json['correctAnswers'] ?? 0,
      totalGames: json['totalGames'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      bestStreak: json['bestStreak'] ?? 0,
      solvedPuzzleIds: List<String>.from(json['solvedPuzzleIds'] ?? []),
      lastPlayedDate: json['lastPlayedDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['lastPlayedDate'])
          : null,
    );
  }
}
