import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İstatistikler')),
      body: Consumer<FlashcardProvider>(
        builder: (context, provider, child) {
          final stats = provider.getStatistics();
          final total = stats['total'] as int;
          final mastered = stats['mastered'] as int;
          final learning = stats['learning'] as int;
          final newCards = stats['newCards'] as int;
          final dueNow = stats['dueNow'] as int;
          final masteryRate = stats['masteryRate'] as double;
          final levelDist = stats['levelDistribution'] as Map<int, int>;

          if (total == 0) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.analytics_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Henüz kart eklenmedi.', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('Kart ekledikten sonra istatistikler burada görünecek.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Genel Bakış Kartı
              _buildOverviewCard(context, total, mastered, learning, newCards, dueNow, masteryRate),
              const SizedBox(height: 20),

              // Öğrenme Durumu
              const Text('Öğrenme Durumu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildProgressSection(context, total, mastered, learning, newCards),
              const SizedBox(height: 20),

              // Seviye Dağılımı
              const Text('Seviye Dağılımı', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildLevelDistribution(context, levelDist, total),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context, int total, int mastered, int learning, int newCards, int dueNow, double masteryRate) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text('Hakimiyet Oranı', style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          Text(
            '%${masteryRate.toStringAsFixed(1)}',
            style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMiniStat('Toplam', total.toString(), Icons.layers),
              _buildMiniStat('Bekleyen', dueNow.toString(), Icons.access_time),
              _buildMiniStat('Öğrenildi', mastered.toString(), Icons.check_circle),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  Widget _buildProgressSection(BuildContext context, int total, int mastered, int learning, int newCards) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProgressRow(context, 'Öğrenildi (Seviye 4+)', mastered, total, Colors.green),
            const SizedBox(height: 12),
            _buildProgressRow(context, 'Öğreniliyor (Seviye 1-3)', learning, total, Colors.amber),
            const SizedBox(height: 12),
            _buildProgressRow(context, 'Yeni (Seviye 0)', newCards, total, Colors.blueAccent),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(BuildContext context, String label, int count, int total, Color color) {
    final ratio = total > 0 ? count / total : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label, style: const TextStyle(fontSize: 14))),
            Text('$count / $total', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 10,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildLevelDistribution(BuildContext context, Map<int, int> levelDist, int total) {
    final levelNames = {
      0: 'Seviye 0 — Yeni',
      1: 'Seviye 1 — 1 Saat',
      2: 'Seviye 2 — 7 Saat',
      3: 'Seviye 3 — 1 Gün',
      4: 'Seviye 4 — 1 Hafta',
    };
    final levelColors = {
      0: Colors.blueAccent,
      1: const Color(0xFFFF9800),
      2: const Color(0xFFFFC107),
      3: const Color(0xFF4CAF50),
      4: const Color(0xFF00BCD4),
    };

    // 0'dan 4'e kadar + varsa 5+
    final maxLevel = levelDist.keys.fold(4, (a, b) => a > b ? a : b);
    final levels = List.generate(maxLevel + 1, (i) => i);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: levels.map((level) {
            final count = levelDist[level] ?? 0;
            final ratio = total > 0 ? count / total : 0.0;
            final name = levelNames[level] ?? 'Seviye $level — Öğrenildi 🎉';
            final color = levelColors[level] ?? Colors.green;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Text(name, style: const TextStyle(fontSize: 13))),
                      Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      backgroundColor: color.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
