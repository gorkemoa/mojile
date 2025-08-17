import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/game_provider.dart';
import 'home_screen.dart';

class ScoreScreen extends StatelessWidget {
  const ScoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oyun Sonucu'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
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
                    // Başarı ikonu
                    const Icon(
                      Icons.emoji_events,
                      size: 100,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 30),
                    
                    // Sonuç kartı
                    _buildResultCard(gameProvider),
                    const SizedBox(height: 30),
                    
                    // İstatistik kartları
                    _buildStatsCards(gameProvider),
                    const SizedBox(height: 30),
                    
                    // Butonlar
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildActionButton(
                            context,
                            'Ana Sayfaya Dön',
                            Icons.home,
                            Colors.green,
                            () => _goToHome(context),
                          ),
                          const SizedBox(height: 20),
                          
                          _buildActionButton(
                            context,
                            'Paylaş',
                            Icons.share,
                            Colors.orange,
                            () => _shareScore(gameProvider),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultCard(GameProvider gameProvider) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Colors.white, Colors.grey],
          ),
        ),
        child: Column(
          children: [
            Text(
              'Oyun Tamamlandı!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildResultItem(
                  'Bu Oyun',
                  '${gameProvider.currentGameScore}',
                  Icons.stars,
                  Colors.orange,
                ),
                _buildResultItem(
                  'Doğru',
                  '${gameProvider.currentGameCorrect}',
                  Icons.check_circle,
                  Colors.green,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStatsCards(GameProvider gameProvider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Toplam Puan',
            '${gameProvider.gameState.totalScore}',
            Icons.stars,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _buildStatCard(
            'Toplam Doğru',
            '${gameProvider.gameState.correctAnswers}',
            Icons.check_circle,
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.white,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 24),
        label: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 5,
        ),
      ),
    );
  }

  void _goToHome(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.resetGame();
    
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  void _shareScore(GameProvider gameProvider) {
    final shareText = '''
🎮 Emoji Kombinasyon Oyunu Sonucum! 🎮

Bu oyunda ${gameProvider.currentGameScore} puan kazandım! 🏆
Doğru cevap sayısı: ${gameProvider.currentGameCorrect} ✅

Toplam puanım: ${gameProvider.gameState.totalScore} ⭐
En iyi streak'im: ${gameProvider.gameState.bestStreak} 🔥

Sen de oyna ve beni geçmeye çalış! 😄
    ''';

    Share.share(shareText, subject: 'Emoji Kombinasyon Oyunu Sonucum');
  }
}
