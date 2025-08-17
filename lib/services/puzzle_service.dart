import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/puzzle.dart';

class PuzzleService {
  static const String _puzzlesPath = 'assets/json/puzzles.json';
  
  PuzzleData? _puzzleData;
  
  Future<PuzzleData> loadPuzzles() async {
    if (_puzzleData != null) {
      return _puzzleData!;
    }
    
    try {
      final String jsonString = await rootBundle.loadString(_puzzlesPath);
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      _puzzleData = PuzzleData.fromJson(jsonData);
      return _puzzleData!;
    } catch (e) {
      throw Exception('Puzzle verileri yüklenemedi: $e');
    }
  }
  
  List<Puzzle> getRandomPuzzles(int count) {
    if (_puzzleData == null) return [];
    
    final List<Puzzle> allPuzzles = List.from(_puzzleData!.puzzles);
    allPuzzles.shuffle();
    return allPuzzles.take(count).toList();
  }
  
  Puzzle? getDailyPuzzle(int dayOffset) {
    if (_puzzleData == null || _puzzleData!.dailyIds.isEmpty) return null;
    
    final int index = dayOffset % _puzzleData!.dailyIds.length;
    final String dailyId = _puzzleData!.dailyIds[index];
    
    return _puzzleData!.puzzles.firstWhere(
      (puzzle) => puzzle.id == dailyId,
      orElse: () => _puzzleData!.puzzles.first,
    );
  }
  
  List<Puzzle> getPuzzlesByCategory(String category) {
    if (_puzzleData == null) return [];
    
    return _puzzleData!.puzzles
        .where((puzzle) => puzzle.category == category)
        .toList();
  }
  
  Puzzle? getPuzzleById(String id) {
    if (_puzzleData == null) return null;
    
    try {
      return _puzzleData!.puzzles.firstWhere((puzzle) => puzzle.id == id);
    } catch (e) {
      return null;
    }
  }
}
