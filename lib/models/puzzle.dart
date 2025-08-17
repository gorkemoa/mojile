class Puzzle {
  final String id;
  final List<String> emojis;
  final String answer;
  final List<String> answerSynonyms;
  final String category;
  final String hint;

  Puzzle({
    required this.id,
    required this.emojis,
    required this.answer,
    required this.answerSynonyms,
    required this.category,
    required this.hint,
  });

  factory Puzzle.fromJson(Map<String, dynamic> json) {
    return Puzzle(
      id: json['id'] as String,
      emojis: List<String>.from(json['emojis']),
      answer: json['answer'] as String,
      answerSynonyms: List<String>.from(json['answerSynonyms']),
      category: json['category'] as String,
      hint: json['hint'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'emojis': emojis,
      'answer': answer,
      'answerSynonyms': answerSynonyms,
      'category': category,
      'hint': hint,
    };
  }
}

class PuzzleData {
  final List<Puzzle> puzzles;
  final List<String> dailyIds;

  PuzzleData({
    required this.puzzles,
    required this.dailyIds,
  });

  factory PuzzleData.fromJson(Map<String, dynamic> json) {
    return PuzzleData(
      puzzles: (json['puzzles'] as List)
          .map((puzzleJson) => Puzzle.fromJson(puzzleJson))
          .toList(),
      dailyIds: List<String>.from(json['dailyIds']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'puzzles': puzzles.map((puzzle) => puzzle.toJson()).toList(),
      'dailyIds': dailyIds,
    };
  }
}
