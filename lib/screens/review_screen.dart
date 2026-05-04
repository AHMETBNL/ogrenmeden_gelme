import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tekrar Modu')),
      body: Consumer<FlashcardProvider>(
        builder: (context, provider, child) {
          final dueCards = provider.dueFlashcards;

          if (dueCards.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
                  const SizedBox(height: 16),
                  const Text('Tebrikler! Bekleyen tekrar yok.', style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Ana Ekrana Dön'),
                  )
                ],
              ),
            );
          }

          final currentCard = dueCards.first;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
