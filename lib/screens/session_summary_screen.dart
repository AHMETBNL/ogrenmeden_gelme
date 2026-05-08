import 'package:flutter/material.dart';

class SessionSummaryScreen extends StatelessWidget {
  final int remembered;
  final int forgotten;
  final int total;

  const SessionSummaryScreen({
    super.key,
    required this.remembered,
    required this.forgotten,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total > 0 ? remembered / total : 0.0;
    final emoji = ratio >= 0.8
        ? '🎉'
        : ratio >= 0.5
            ? '💪'
            : '📚';
    final message = ratio >= 0.8
        ? 'Harika! Mükemmel performans!'
        : ratio >= 0.5
            ? 'İyi gidiyorsun, tekrar etmeye devam!'
            : 'Biraz daha pratik yapmalısın.';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Emoji
              Text(emoji, style: const TextStyle(fontSize: 72), textAlign: TextAlign.center),
              const SizedBox(height: 16),

              // Başlık
              const Text(
                'Oturum Tamamlandı!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Sonuç kartı
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF6366F1).withValues(alpha: 0.15),
                      const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    // Progress ring
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 120,
                            height: 120,
                            child: CircularProgressIndicator(
                              value: ratio,
                              strokeWidth: 10,
                              backgroundColor: Colors.grey.withValues(alpha: 0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                ratio >= 0.8 ? Colors.green : ratio >= 0.5 ? Colors.amber : Colors.redAccent,
                              ),
                            ),
                          ),
                          Text(
                            '%${(ratio * 100).toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Detay satırları
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatColumn('Toplam', total.toString(), Colors.blueAccent),
                        _buildStatColumn('Hatırladım', remembered.toString(), Colors.green),
                        _buildStatColumn('Unuttum', forgotten.toString(), Colors.redAccent),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Butonlar
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(Icons.home),
                label: const Text('Ana Ekrana Dön', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }
}
