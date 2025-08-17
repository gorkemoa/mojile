import '../models/puzzle.dart';

class AnswerCheckerService {
  static const Map<String, String> _turkishCharMap = {
    'ç': 'c', 'Ç': 'C',
    'ğ': 'g', 'Ğ': 'G',
    'ı': 'i', 'I': 'I',
    'İ': 'I', 'i': 'i',
    'ö': 'o', 'Ö': 'O',
    'ş': 's', 'Ş': 'S',
    'ü': 'u', 'Ü': 'U',
  };

  /// Türkçe karakterleri normalize eder
  String _normalizeTurkishChars(String text) {
    String normalized = text;
    _turkishCharMap.forEach((turkish, latin) {
      normalized = normalized.replaceAll(turkish, latin);
    });
    return normalized;
  }

  /// Metni temizler (küçük harfe çevirir, fazla boşlukları kaldırır)
  String _cleanText(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[^\w\s]'), '');
  }

  /// Levenshtein mesafesini hesaplar
  int _levenshteinDistance(String s1, String s2) {
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    List<int> v0 = List<int>.filled(s2.length + 1, 0);
    List<int> v1 = List<int>.filled(s2.length + 1, 0);

    for (int i = 0; i <= s2.length; i++) {
      v0[i] = i;
    }

    for (int i = 0; i < s1.length; i++) {
      v1[0] = i + 1;

      for (int j = 0; j < s2.length; j++) {
        int cost = s1[i] == s2[j] ? 0 : 1;
        v1[j + 1] = [v1[j] + 1, v0[j + 1] + 1, v0[j] + cost].reduce((a, b) => a < b ? a : b);
      }

      List<int> temp = v0;
      v0 = v1;
      v1 = temp;
    }

    return v0[s2.length];
  }

  /// Fuzzy eşleşme ile cevabı kontrol eder
  bool checkAnswer(String userAnswer, Puzzle puzzle, {double similarityThreshold = 0.8}) {
    if (userAnswer.trim().isEmpty) return false;

    // Ana cevabı kontrol et
    if (_isAnswerCorrect(userAnswer, puzzle.answer, similarityThreshold)) {
      return true;
    }

    // Eş anlamlıları kontrol et
    for (String synonym in puzzle.answerSynonyms) {
      if (_isAnswerCorrect(userAnswer, synonym, similarityThreshold)) {
        return true;
      }
    }

    return false;
  }

  /// Tek bir cevabı kontrol eder
  bool _isAnswerCorrect(String userAnswer, String correctAnswer, double similarityThreshold) {
    String cleanUser = _cleanText(userAnswer);
    String cleanCorrect = _cleanText(correctAnswer);
    
    // Tam eşleşme kontrolü
    if (cleanUser == cleanCorrect) return true;
    
    // Türkçe karakter normalizasyonu ile kontrol
    String normalizedUser = _normalizeTurkishChars(cleanUser);
    String normalizedCorrect = _normalizeTurkishChars(cleanCorrect);
    
    if (normalizedUser == normalizedCorrect) return true;
    
    // Fuzzy eşleşme kontrolü
    int distance = _levenshteinDistance(normalizedUser, normalizedCorrect);
    int maxLength = normalizedUser.length > normalizedCorrect.length 
        ? normalizedUser.length 
        : normalizedCorrect.length;
    
    if (maxLength == 0) return false;
    
    double similarity = 1.0 - (distance / maxLength);
    return similarity >= similarityThreshold;
  }

  /// Cevap benzerlik skorunu hesaplar (0.0 - 1.0)
  double getAnswerSimilarity(String userAnswer, Puzzle puzzle) {
    if (userAnswer.trim().isEmpty) return 0.0;

    double bestSimilarity = 0.0;
    
    // Ana cevap ile benzerlik
    double mainSimilarity = _getTextSimilarity(userAnswer, puzzle.answer);
    if (mainSimilarity > bestSimilarity) bestSimilarity = mainSimilarity;
    
    // Eş anlamlılar ile benzerlik
    for (String synonym in puzzle.answerSynonyms) {
      double synonymSimilarity = _getTextSimilarity(userAnswer, synonym);
      if (synonymSimilarity > bestSimilarity) bestSimilarity = synonymSimilarity;
    }
    
    return bestSimilarity;
  }

  /// İki metin arasındaki benzerliği hesaplar
  double _getTextSimilarity(String text1, String text2) {
    String clean1 = _cleanText(text1);
    String clean2 = _cleanText(text2);
    
    if (clean1 == clean2) return 1.0;
    
    String normalized1 = _normalizeTurkishChars(clean1);
    String normalized2 = _normalizeTurkishChars(clean2);
    
    if (normalized1 == normalized2) return 1.0;
    
    int distance = _levenshteinDistance(normalized1, normalized2);
    int maxLength = normalized1.length > normalized2.length 
        ? normalized1.length 
        : normalized2.length;
    
    if (maxLength == 0) return 0.0;
    
    return 1.0 - (distance / maxLength);
  }
}
