import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import 'add_card_screen.dart';
import 'review_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _formatDate(DateTime date) {
    if (date.isBefore(DateTime.now())) return 'Şimdi';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Öğrenmeden Gelme', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<FlashcardProvider>(
        builder: (context, provider, child) {
          final dueCards = provider.dueFlashcards;
          final allCards = provider.allFlashcards;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildStatsCard(context, dueCards.length, allCards.length),
              const SizedBox(height: 24),
              if (dueCards.isNotEmpty)
                _buildStartReviewButton(context, dueCards.length),
              const SizedBox(height: 24),
              const Text('Tüm Kartlar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              allCards.isEmpty
                  ? const Center(child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('Henüz hiç kart eklemedin. Sağ alttaki butondan başlayabilirsin!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                    ))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: allCards.length,
                      itemBuilder: (context, index) {
                        final card = allCards[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text(card.question, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Seviye: ${card.level} • Sonraki: ${_formatDate(card.nextReviewTime)}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => provider.deleteFlashcard(card.id!),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCardScreen()));
        },
        icon: const Icon(Icons.add),
        label: const Text('Yeni Kart'),
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context, int due, int total) {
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
          const Text('Tekrar Bekleyen Kart', style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          Text('$due', style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Toplam Kart: $total', style: const TextStyle(color: Colors.white54, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildStartReviewButton(BuildContext context, int dueCount) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text('Hemen Tekrar Et ($dueCount)', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}
