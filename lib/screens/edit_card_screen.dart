import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/flashcard.dart';
import '../providers/flashcard_provider.dart';

class EditCardScreen extends StatefulWidget {
  final Flashcard card;
  const EditCardScreen({super.key, required this.card});

  @override
  State<EditCardScreen> createState() => _EditCardScreenState();
}

class _EditCardScreenState extends State<EditCardScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _questionController;
  late final TextEditingController _answerController;

  @override
  void initState() {
    super.initState();
    _questionController = TextEditingController(text: widget.card.question);
    _answerController = TextEditingController(text: widget.card.answer);
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final newQ = _questionController.text.trim();
    final newA = _answerController.text.trim();

    // Değişiklik yapılmadıysa uyar
    if (newQ == widget.card.question && newA == widget.card.answer) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Herhangi bir değişiklik yapılmadı.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    context.read<FlashcardProvider>().editFlashcard(widget.card, newQ, newA);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✏️ Kart güncellendi!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final levelNames = ['Yeni', '1 Saat', '7 Saat', '1 Gün', '1 Hafta', 'Öğrenildi'];
    final levelName = widget.card.level < levelNames.length
        ? levelNames[widget.card.level]
        : 'Öğrenildi';

    return Scaffold(
      appBar: AppBar(title: const Text('Kartı Düzenle')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kart istatistik bandı
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatItem(context, 'Seviye', levelName, Icons.trending_up),
                        _buildStatItem(context, 'Tekrar', '${widget.card.totalReviews}', Icons.repeat),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatItem(
                          context,
                          'Başarı',
                          widget.card.totalReviews > 0
                              ? '%${((widget.card.correctReviews / widget.card.totalReviews) * 100).toStringAsFixed(0)}'
                              : '%0',
                          Icons.done_all,
                        ),
                        _buildStatItem(
                          context,
                          'Sonraki',
                          _formatDate(widget.card.nextReviewTime),
                          Icons.access_time,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _questionController,
                decoration: const InputDecoration(
                  labelText: 'Soru / Terim',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.help_outline),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Soru alanı boş bırakılamaz!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _answerController,
                decoration: const InputDecoration(
                  labelText: 'Cevap / Anlam',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lightbulb_outline),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Cevap alanı boş bırakılamaz!';
                  }
                  return null;
                },
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                label: const Text('Değişiklikleri Kaydet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    if (date.isBefore(DateTime.now())) return 'Şimdi';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }
}
