import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import 'add_card_screen.dart';
import 'edit_card_screen.dart';
import 'review_screen.dart';
import 'stats_screen.dart';

import 'upcoming_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    if (date.isBefore(DateTime.now())) return 'Şimdi';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _levelLabel(int level) {
    switch (level) {
      case 0: return 'Yeni';
      case 1: return '1 Saat';
      case 2: return '7 Saat';
      case 3: return '1 Gün';
      case 4: return '1 Hafta';
      default: return 'Öğrenildi ✅';
    }
  }

  Color _levelColor(int level) {
    switch (level) {
      case 0: return Colors.blueAccent;
      case 1: return Colors.orange;
      case 2: return Colors.amber;
      case 3: return Colors.lightGreen;
      case 4: return Colors.teal;
      default: return Colors.green;
    }
  }

  Future<void> _confirmDelete(BuildContext context, FlashcardProvider provider, int id, String question) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kartı Sil'),
        content: Text('"$question" kartını silmek istediğinden emin misin?\n\nBu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      provider.deleteFlashcard(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🗑️ Kart silindi.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Öğrenmeden Gelme', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.event_note),
            tooltip: 'Yaklaşan Hatırlatmalar',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const UpcomingScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'İstatistikler',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen()));
            },
          ),
        ],
      ),
      body: Consumer<FlashcardProvider>(
        builder: (context, provider, child) {
          final dueCards = provider.dueFlashcards;
          final allCards = provider.allFlashcards;

          // Arama filtresi
          final filteredCards = _searchQuery.isEmpty
              ? allCards
              : allCards.where((c) =>
                  c.question.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  c.answer.toLowerCase().contains(_searchQuery.toLowerCase())
                ).toList();

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildStatsCard(context, dueCards.length, allCards.length),
              const SizedBox(height: 24),
              if (dueCards.isNotEmpty)
                _buildStartReviewButton(context, dueCards.length, provider),
              const SizedBox(height: 24),

              // Başlık + arama
              Row(
                children: [
                  const Text('Tüm Kartlar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text('${allCards.length} kart', style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 12),

              // Arama alanı
              if (allCards.length > 3)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Kart ara...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                ),

              allCards.isEmpty
                  ? const Center(child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('Henüz hiç kart eklemedin.\nSağ alttaki butondan başlayabilirsin!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                    ))
                  : filteredCards.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Center(child: Text('Aramayla eşleşen kart bulunamadı.', style: TextStyle(color: Colors.grey))),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredCards.length,
                          itemBuilder: (context, index) {
                            final card = filteredCards[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => EditCardScreen(card: card)),
                                  );
                                },
                                title: Text(card.question, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: _levelColor(card.level).withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          _levelLabel(card.level),
                                          style: TextStyle(color: _levelColor(card.level), fontSize: 12, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(child: Text('Sonraki: ${_formatDate(card.nextReviewTime)}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                                    ],
                                  ),
                                ),
                                trailing: PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => EditCardScreen(card: card)),
                                      );
                                    } else if (value == 'delete') {
                                      _confirmDelete(context, provider, card.id!, card.question);
                                    }
                                  },
                                  itemBuilder: (ctx) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit_outlined, color: Colors.blueAccent, size: 20),
                                          SizedBox(width: 12),
                                          Text('Düzenle'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                          SizedBox(width: 12),
                                          Text('Sil', style: TextStyle(color: Colors.redAccent)),
                                        ],
                                      ),
                                    ),
                                  ],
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

  Widget _buildStartReviewButton(BuildContext context, int dueCount, FlashcardProvider provider) {
    return ElevatedButton(
      onPressed: () {
        provider.resetSessionStats();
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
