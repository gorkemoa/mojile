import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/game_state.dart';
import 'home_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
        backgroundColor: Colors.grey,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.grey, Colors.blueGrey],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Profil kartı
                _buildProfileCard(context),
                const SizedBox(height: 30),
                
                // Ayarlar listesi
                Expanded(
                  child: _buildSettingsList(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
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
                // Avatar
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue,
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 15),
                
                // Kullanıcı bilgileri
                Text(
                  'Oyun Oyuncusu',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 10),
                
                // İstatistikler
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildProfileStat(
                      'Seviye',
                      _calculateLevel(gameProvider.gameState.totalScore).toString(),
                      Icons.trending_up,
                    ),
                    _buildProfileStat(
                      'Deneyim',
                      '${gameProvider.gameState.totalScore} XP',
                      Icons.stars,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue, size: 20),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsList(BuildContext context) {
    return ListView(
      children: [
        _buildSettingsSection(
          'Oyun',
          [
            _buildSettingsTile(
              'Oyun İstatistikleri',
              Icons.analytics,
              Colors.blue,
              () => _showGameStats(context),
            ),
            _buildSettingsTile(
              'Başarılar',
              Icons.emoji_events,
              Colors.orange,
              () => _showAchievements(context),
            ),
          ],
        ),
        
        const SizedBox(height: 20),
        
        _buildSettingsSection(
          'Uygulama',
          [
            _buildSettingsTile(
              'Hakkında',
              Icons.info,
              Colors.green,
              () => _showAbout(context),
            ),
            _buildSettingsTile(
              'Sürüm',
              Icons.system_update,
              Colors.purple,
              () => _showVersion(context),
            ),
          ],
        ),
        
        const SizedBox(height: 20),
        
        _buildSettingsSection(
          'Veri',
          [
            _buildSettingsTile(
              'Verileri Temizle',
              Icons.delete_forever,
              Colors.red,
              () => _showClearDataDialog(context),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 15, bottom: 10),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  int _calculateLevel(int totalScore) {
    if (totalScore < 100) return 1;
    if (totalScore < 300) return 2;
    if (totalScore < 600) return 3;
    if (totalScore < 1000) return 4;
    if (totalScore < 1500) return 5;
    if (totalScore < 2100) return 6;
    if (totalScore < 2800) return 7;
    if (totalScore < 3600) return 8;
    if (totalScore < 4500) return 9;
    return 10;
  }

  void _showGameStats(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Oyun İstatistikleri'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatRow('Toplam Puan', '${gameProvider.gameState.totalScore}'),
            _buildStatRow('Toplam Doğru', '${gameProvider.gameState.correctAnswers}'),
            _buildStatRow('Toplam Oyun', '${gameProvider.gameState.totalGames}'),
            _buildStatRow('Mevcut Streak', '${gameProvider.gameState.currentStreak}'),
            _buildStatRow('En İyi Streak', '${gameProvider.gameState.bestStreak}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showAchievements(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final achievements = _getAchievements(gameProvider.gameState);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Başarılar'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final achievement = achievements[index];
              return ListTile(
                leading: Icon(
                  achievement['icon'] as IconData,
                  color: achievement['unlocked'] as bool ? Colors.orange : Colors.grey,
                ),
                title: Text(achievement['title'] as String),
                subtitle: Text(achievement['description'] as String),
                trailing: achievement['unlocked'] as bool
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.lock, color: Colors.grey),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getAchievements(GameState gameState) {
    return [
      {
        'title': 'İlk Adım',
        'description': 'İlk puzzle\'ı çöz',
        'icon': Icons.star,
        'unlocked': gameState.correctAnswers >= 1,
      },
      {
        'title': 'Başlangıç',
        'description': '5 puzzle çöz',
        'icon': Icons.stars,
        'unlocked': gameState.correctAnswers >= 5,
      },
      {
        'title': 'Deneyimli',
        'description': '25 puzzle çöz',
        'icon': Icons.emoji_events,
        'unlocked': gameState.correctAnswers >= 25,
      },
      {
        'title': 'Uzman',
        'description': '50 puzzle çöz',
        'icon': Icons.workspace_premium,
        'unlocked': gameState.correctAnswers >= 50,
      },
      {
        'title': 'Streak Ustası',
        'description': '7 gün üst üste oyna',
        'icon': Icons.local_fire_department,
        'unlocked': gameState.bestStreak >= 7,
      },
      {
        'title': 'Puan Avcısı',
        'description': '1000 puan topla',
        'icon': Icons.trending_up,
        'unlocked': gameState.totalScore >= 1000,
      },
    ];
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hakkında'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Emoji Kombinasyon Oyunu'),
            SizedBox(height: 10),
            Text('Versiyon: 1.0.0'),
            SizedBox(height: 10),
            Text('Bu uygulama emoji kombinasyonlarını tahmin ederek oynanan bir kelime oyunudur.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showVersion(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sürüm Bilgisi'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Emoji Kombinasyon Oyunu'),
            SizedBox(height: 10),
            Text('Sürüm: 1.0.0'),
            SizedBox(height: 10),
            Text('Build: 1'),
            SizedBox(height: 10),
            Text('© 2024 Tüm hakları saklıdır.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Verileri Temizle'),
        content: const Text(
          'Tüm oyun verileriniz silinecek. Bu işlem geri alınamaz. Devam etmek istediğinizden emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearAllData(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Temizle'),
          ),
        ],
      ),
    );
  }

  void _clearAllData(BuildContext context) async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    await gameProvider.clearAllData();
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tüm veriler temizlendi.'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
    }
  }
}
