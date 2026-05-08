import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import '../models/flashcard.dart';

class UpcomingScreen extends StatelessWidget {
  const UpcomingScreen({super.key});

  String _timeUntil(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);

    if (difference.isNegative) return 'Şimdi';
    if (difference.inDays > 0) return '${difference.inDays} gün sonra';
    if (difference.inHours > 0) return '${difference.inHours} saat sonra';
    if (difference.inMinutes > 0) return '${difference.inMinutes} dakika sonra';
    return 'Birazdan';
  }

  Color _getTimeColor(DateTime date) {
    final difference = date.difference(DateTime.now());
    if (difference.isNegative || difference.inMinutes < 60) return Colors.redAccent;
    if (difference.inHours < 24) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yaklaşan Hatırlatmalar')),
      body: Consumer<FlashcardProvider>(
        builder: (context, provider, child) {
          final allCards = provider.allFlashcards;
          // Sadece gelecekteki kartları al ve zamana göre sırala
          final upcomingCards = allCards
              .where((c) => c.nextReviewTime.isAfter(DateTime.now()))
              .toList()
            ..sort((a, b) => a.nextReviewTime.compareTo(b.nextReviewTime));

          if (upcomingCards.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_available, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Yaklaşan hatırlatma yok.', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('Tüm tekrarlarını tamamlamışsın!', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: upcomingCards.length,
            itemBuilder: (context, index) {
              final card = upcomingCards[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getTimeColor(card.nextReviewTime).withValues(alpha: 0.2),
                    child: Icon(Icons.timer, color: _getTimeColor(card.nextReviewTime)),
                  ),
                  title: Text(card.question, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Seviye ${card.level} • Toplam Tekrar: ${card.totalReviews}'),
                  trailing: Text(
                    _timeUntil(card.nextReviewTime),
                    style: TextStyle(
                      color: _getTimeColor(card.nextReviewTime),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
