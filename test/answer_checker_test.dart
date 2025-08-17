import 'package:flutter_test/flutter_test.dart';
import 'package:mojile/models/puzzle.dart';
import 'package:mojile/services/answer_checker_service.dart';

void main() {
  group('AnswerCheckerService Tests', () {
    late AnswerCheckerService answerChecker;
    late Puzzle testPuzzle;

    setUp(() {
      answerChecker = AnswerCheckerService();
      testPuzzle = Puzzle(
        id: 'test1',
        emojis: ['🍕', '🚗'],
        answer: 'Pizza kuryesi',
        answerSynonyms: ['pizza kurye', 'pizza dağıtım'],
        category: 'orta',
        hint: 'İki kelime, p... k...',
      );
    });

    group('Exact Match Tests', () {
      test('should return true for exact match', () {
        expect(answerChecker.checkAnswer('Pizza kuryesi', testPuzzle), isTrue);
      });

      test('should return true for exact match with synonyms', () {
        expect(answerChecker.checkAnswer('pizza kurye', testPuzzle), isTrue);
        expect(answerChecker.checkAnswer('pizza dağıtım', testPuzzle), isTrue);
      });

      test('should return false for wrong answer', () {
        expect(answerChecker.checkAnswer('yanlış cevap', testPuzzle), isFalse);
      });
    });

    group('Turkish Character Normalization Tests', () {
      test('should handle Turkish characters correctly', () {
        expect(answerChecker.checkAnswer('Pizza kuryesi', testPuzzle), isTrue);
        expect(answerChecker.checkAnswer('pizza kuryesi', testPuzzle), isTrue);
      });

      test('should handle mixed case with Turkish characters', () {
        expect(answerChecker.checkAnswer('PİZZA KURYESİ', testPuzzle), isTrue);
        expect(answerChecker.checkAnswer('PiZzA kUrYeSi', testPuzzle), isTrue);
      });
    });

    group('Fuzzy Match Tests', () {
      test('should handle minor typos', () {
        expect(answerChecker.checkAnswer('pizza kurye', testPuzzle), isTrue);
        expect(answerChecker.checkAnswer('pizza kuryesi', testPuzzle), isTrue);
      });

      test('should handle extra spaces', () {
        expect(answerChecker.checkAnswer('  pizza   kuryesi  ', testPuzzle), isTrue);
      });

      test('should handle missing spaces', () {
        expect(answerChecker.checkAnswer('pizzakuryesi', testPuzzle), isTrue);
      });
    });

    group('Edge Cases', () {
      test('should return false for empty answer', () {
        expect(answerChecker.checkAnswer('', testPuzzle), isFalse);
        expect(answerChecker.checkAnswer('   ', testPuzzle), isFalse);
      });

      test('should handle very different answers', () {
        expect(answerChecker.checkAnswer('tamamen farklı bir şey', testPuzzle), isFalse);
      });
    });

    group('Similarity Score Tests', () {
      test('should return correct similarity for exact match', () {
        expect(answerChecker.getAnswerSimilarity('Pizza kuryesi', testPuzzle), 1.0);
      });

      test('should return correct similarity for close match', () {
        final similarity = answerChecker.getAnswerSimilarity('pizza kurye', testPuzzle);
        expect(similarity, greaterThan(0.8));
        expect(similarity, lessThanOrEqualTo(1.0));
      });

      test('should return low similarity for wrong answer', () {
        final similarity = answerChecker.getAnswerSimilarity('yanlış cevap', testPuzzle);
        expect(similarity, lessThan(0.5));
      });
    });

    group('Puzzle with Multiple Emojis', () {
      late Puzzle multiEmojiPuzzle;

      setUp(() {
        multiEmojiPuzzle = Puzzle(
          id: 'test2',
          emojis: ['🍎', '🍊', '🍌'],
          answer: 'Meyve sepeti',
          answerSynonyms: ['meyve tabağı', 'meyve çeşitleri'],
          category: 'orta',
          hint: 'Üç farklı meyve türü',
        );
      });

      test('should handle multiple emoji puzzle correctly', () {
        expect(answerChecker.checkAnswer('Meyve sepeti', multiEmojiPuzzle), isTrue);
        expect(answerChecker.checkAnswer('meyve tabağı', multiEmojiPuzzle), isTrue);
        expect(answerChecker.checkAnswer('meyve çeşitleri', multiEmojiPuzzle), isTrue);
      });
    });
  });
}
