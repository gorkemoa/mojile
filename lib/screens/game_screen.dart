import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/puzzle.dart';
import 'score_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final TextEditingController _answerController = TextEditingController();
  final FocusNode _answerFocusNode = FocusNode();

  @override
  void dispose() {
    _answerController.dispose();
    _answerFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oyun'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          if (!gameProvider.isGameActive) {
            return _buildGameEnded(context, gameProvider);
          }

          final currentPuzzle = gameProvider.currentPuzzle;
          if (currentPuzzle == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue, Colors.lightBlue],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // İlerleme göstergesi
                    _buildProgressIndicator(gameProvider),
                    const SizedBox(height: 30),
                    
                    // Emoji kombinasyonu
                    _buildEmojiCombination(currentPuzzle),
                    const SizedBox(height: 40),
                    
                    // Cevap girişi
                    _buildAnswerInput(gameProvider),
                    const SizedBox(height: 30),
                    
                    // Kontrol butonları
                    _buildControlButtons(gameProvider),
                    const SizedBox(height: 20),
                    
                    // İpucu butonu
                    if (!gameProvider.isHintUsed)
                      _buildHintButton(gameProvider, currentPuzzle),
                    
                    const Spacer(),
                    
                    // Pas geç butonu
                    _buildSkipButton(gameProvider),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressIndicator(GameProvider gameProvider) {
    final progress = (gameProvider.currentPuzzleIndex + 1) / gameProvider.currentGamePuzzles.length;
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Soru ${gameProvider.currentPuzzleIndex + 1}/${gameProvider.currentGamePuzzles.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Puan: ${gameProvider.currentGameScore}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.white.withOpacity(0.3),
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          minHeight: 8,
        ),
      ],
    );
  }

  Widget _buildEmojiCombination(Puzzle puzzle) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: puzzle.emojis.map((emoji) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 60),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAnswerInput(GameProvider gameProvider) {
    return TextField(
      controller: _answerController,
      focusNode: _answerFocusNode,
      onChanged: gameProvider.updateAnswer,
      decoration: InputDecoration(
        hintText: 'Cevabınızı yazın...',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        suffixIcon: IconButton(
          icon: const Icon(Icons.send),
          onPressed: () => _checkAnswer(gameProvider),
        ),
      ),
      style: const TextStyle(fontSize: 18),
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => _checkAnswer(gameProvider),
    );
  }

  Widget _buildControlButtons(GameProvider gameProvider) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => _checkAnswer(gameProvider),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text(
              'Kontrol Et',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHintButton(GameProvider gameProvider, Puzzle puzzle) {
    return ElevatedButton.icon(
      onPressed: () => _showHint(gameProvider, puzzle),
      icon: const Icon(Icons.lightbulb),
      label: const Text('İpucu Al'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  Widget _buildSkipButton(GameProvider gameProvider) {
    return TextButton(
      onPressed: () => _skipPuzzle(gameProvider),
      child: const Text(
        'Pas Geç',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  Widget _buildGameEnded(BuildContext context, GameProvider gameProvider) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.blue, Colors.lightBlue],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.emoji_events,
                size: 100,
                color: Colors.white,
              ),
              const SizedBox(height: 30),
              Text(
                'Oyun Bitti!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Toplam Puan: ${gameProvider.currentGameScore}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => _goToScoreScreen(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Sonuçları Gör',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _checkAnswer(GameProvider gameProvider) async {
    if (_answerController.text.trim().isEmpty) return;

    final isCorrect = await gameProvider.checkAnswer();
    
    if (isCorrect) {
      _showCorrectAnswerDialog();
    } else {
      _showWrongAnswerDialog();
    }
  }

  void _showHint(GameProvider gameProvider, Puzzle puzzle) {
    gameProvider.useHint();
    _showHintDialog(puzzle.hint);
  }

  void _skipPuzzle(GameProvider gameProvider) {
    gameProvider.skipPuzzle();
    _answerController.clear();
    gameProvider.updateAnswer('');
  }

  void _showCorrectAnswerDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 30),
            SizedBox(width: 10),
            Text('Doğru Cevap!'),
          ],
        ),
        content: const Text('Tebrikler! Doğru cevabı buldunuz.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _nextPuzzle();
            },
            child: const Text('Devam Et'),
          ),
        ],
      ),
    );
  }

  void _showWrongAnswerDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cancel, color: Colors.red, size: 30),
            SizedBox(width: 10),
            Text('Yanlış Cevap'),
          ],
        ),
        content: const Text('Tekrar deneyin veya ipucu kullanın.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showHintDialog(String hint) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lightbulb, color: Colors.orange, size: 30),
            SizedBox(width: 10),
            Text('İpucu'),
          ],
        ),
        content: Text(hint),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _nextPuzzle() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.nextPuzzle();
    _answerController.clear();
    gameProvider.updateAnswer('');
    _answerFocusNode.requestFocus();
  }

  void _goToScoreScreen(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ScoreScreen()),
    );
  }
}
