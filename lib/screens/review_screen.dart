import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import 'session_summary_screen.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _showAnswer = false;
  int _initialDueCount = 0;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tekrar Modu')),
      body: Consumer<FlashcardProvider>(
        builder: (context, provider, child) {
          final dueCards = provider.dueFlashcards;

          // İlk açıldığında toplam kart sayısını kaydet
          if (!_initialized && dueCards.isNotEmpty) {
            _initialDueCount = dueCards.length;
            _initialized = true;
          }

          // Tüm kartlar bitti → oturum özeti göster
          if (dueCards.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
                  const SizedBox(height: 16),
                  const Text('Tebrikler! Bekleyen tekrar yok.', style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 24),
                  if (provider.sessionTotal > 0)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SessionSummaryScreen(
                              remembered: provider.sessionRemembered,
                              forgotten: provider.sessionForgotten,
                              total: provider.sessionTotal,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.assessment),
                      label: const Text('Oturum Özetini Gör'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Ana Ekrana Dön'),
                  ),
                ],
              ),
            );
          }

          final currentCard = dueCards.first;
          final completed = _initialDueCount > 0
              ? (_initialDueCount - dueCards.length)
              : 0;
          final progress = _initialDueCount > 0
              ? completed / _initialDueCount
              : 0.0;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Progress bar
                Row(
                  children: [
                    Text(
                      '$completed / $_initialDueCount',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: Colors.grey.withValues(alpha: 0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${dueCards.length} kaldı',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Kart
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (!_showAnswer) {
                        setState(() { _showAnswer = true; });
                      }
                    },
                    child: Card(
                      color: _showAnswer ? Theme.of(context).colorScheme.secondaryContainer : Theme.of(context).colorScheme.surface,
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Seviye etiketi
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Seviye ${currentCard.level}',
                                style: const TextStyle(color: Color(0xFF6366F1), fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text('Soru', style: TextStyle(color: Colors.grey, fontSize: 16)),
                            const SizedBox(height: 16),
                            Text(
                              currentCard.question,
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            if (_showAnswer) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Divider(),
                              ),
                              const Text('Cevap', style: TextStyle(color: Colors.grey, fontSize: 16)),
                              const SizedBox(height: 16),
                              Text(
                                currentCard.answer,
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
                                textAlign: TextAlign.center,
                              ),
                            ] else ...[
                              const Spacer(),
                              const Text('Cevabı görmek için dokunun', style: TextStyle(color: Colors.grey)),
                            ]
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_showAnswer)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            provider.reviewCard(currentCard, false);
                            setState(() { _showAnswer = false; });
                          },
                          icon: const Icon(Icons.close),
                          label: const Text('Unuttum'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent.withValues(alpha: 0.2),
                            foregroundColor: Colors.redAccent,
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            provider.reviewCard(currentCard, true);
                            setState(() { _showAnswer = false; });
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Hatırladım'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.withValues(alpha: 0.2),
                            foregroundColor: Colors.green,
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
