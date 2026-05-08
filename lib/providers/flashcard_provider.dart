import 'package:flutter/material.dart';
import '../models/flashcard.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';

class FlashcardProvider with ChangeNotifier {
  List<Flashcard> _allFlashcards = [];
  List<Flashcard> _dueFlashcards = [];

  // Oturum istatistikleri
  int _sessionRemembered = 0;
  int _sessionForgotten = 0;
  int _sessionTotal = 0;

  List<Flashcard> get allFlashcards => _allFlashcards;
  List<Flashcard> get dueFlashcards => _dueFlashcards;
  int get sessionRemembered => _sessionRemembered;
  int get sessionForgotten => _sessionForgotten;
  int get sessionTotal => _sessionTotal;

  FlashcardProvider() {
    loadFlashcards();
  }

  /// Oturum istatistiklerini sıfırla (yeni tekrar başlatırken çağrılır)
  void resetSessionStats() {
    _sessionRemembered = 0;
    _sessionForgotten = 0;
    _sessionTotal = 0;
  }

  Future<void> loadFlashcards() async {
    _allFlashcards = await DatabaseHelper.instance.readAllFlashcards();
    _dueFlashcards = await DatabaseHelper.instance.readDueFlashcards();
    notifyListeners();
  }

  Future<void> addFlashcard(String question, String answer) async {
    final newCard = Flashcard(
      question: question,
      answer: answer,
      level: 0,
      nextReviewTime: DateTime.now(), // İlk eklendiğinde hemen sorulsun
      createdAt: DateTime.now(),
    );
    final created = await DatabaseHelper.instance.create(newCard);
    // Optimistik: listeye hemen ekle
    _allFlashcards.add(created);
    _dueFlashcards.add(created);
    notifyListeners();
  }

  Future<void> editFlashcard(Flashcard card, String newQuestion, String newAnswer) async {
    final updated = card.copyWith(question: newQuestion, answer: newAnswer);
    await DatabaseHelper.instance.update(updated);
    // Optimistik: UI'da hemen güncelle
    final allIdx = _allFlashcards.indexWhere((c) => c.id == card.id);
    if (allIdx != -1) _allFlashcards[allIdx] = updated;
    final dueIdx = _dueFlashcards.indexWhere((c) => c.id == card.id);
    if (dueIdx != -1) _dueFlashcards[dueIdx] = updated;
    notifyListeners();
  }

  Future<void> updateFlashcard(Flashcard flashcard) async {
    await DatabaseHelper.instance.update(flashcard);
    // Optimistik güncelleme
    final allIdx = _allFlashcards.indexWhere((c) => c.id == flashcard.id);
    if (allIdx != -1) _allFlashcards[allIdx] = flashcard;
    // Due listesinden kaldır (artık due olmayabilir)
    _dueFlashcards.removeWhere((c) => c.id == flashcard.id);
    notifyListeners();
  }

  Future<void> deleteFlashcard(int id) async {
    // Optimistik: Önce UI'dan kaldır, sonra DB'de sil
    _allFlashcards.removeWhere((c) => c.id == id);
    _dueFlashcards.removeWhere((c) => c.id == id);
    notifyListeners();

    // Arka planda DB'den sil
    await DatabaseHelper.instance.delete(id);
    await NotificationService().cancelNotification(id);
  }

  // Spaced Repetition Algoritması
  Future<void> reviewCard(Flashcard card, bool isRemembered) async {
    int newLevel = card.level;
    DateTime nextTime = DateTime.now();

    // Oturum istatistiklerini güncelle
    _sessionTotal++;
    int newTotalReviews = card.totalReviews + 1;
    int newCorrectReviews = card.correctReviews;

    if (isRemembered) {
      _sessionRemembered++;
      newLevel++;
      newCorrectReviews++;
      // Seviyelere göre eklenecek süreler:
      // 1. seviye -> 1 saat
      // 2. seviye -> 7 saat
      // 3. seviye -> 24 saat (1 gün)
      // 4. seviye -> 7 gün
      // 5. seviye -> 30 gün
      switch (newLevel) {
        case 1:
          nextTime = DateTime.now().add(const Duration(hours: 1));
          break;
        case 2:
          nextTime = DateTime.now().add(const Duration(hours: 7));
          break;
        case 3:
          nextTime = DateTime.now().add(const Duration(days: 1));
          break;
        case 4:
          nextTime = DateTime.now().add(const Duration(days: 7));
          break;
        default:
          nextTime = DateTime.now().add(const Duration(days: 30));
          break;
      }
    } else {
      _sessionForgotten++;
      // Unuttuysa başa dön
      newLevel = 0;
      nextTime = DateTime.now().add(const Duration(minutes: 5)); // 5 dk sonra tekrar sorsun
    }

    final updatedCard = card.copyWith(
      level: newLevel,
      nextReviewTime: nextTime,
      totalReviews: newTotalReviews,
      correctReviews: newCorrectReviews,
    );

    await updateFlashcard(updatedCard);
    
    // Bildirimi kur
    await NotificationService().scheduleNotification(
      id: updatedCard.id!,
      title: 'Tekrar Zamanı! 🧠',
      body: 'Bir kartı tekrar etmen gerekiyor: "${updatedCard.question}"',
      scheduledTime: nextTime,
    );
  }

  /// İstatistik hesaplamaları
  Map<String, dynamic> getStatistics() {
    final total = _allFlashcards.length;
    if (total == 0) {
      return {
        'total': 0,
        'mastered': 0,
        'learning': 0,
        'newCards': 0,
        'dueNow': _dueFlashcards.length,
        'levelDistribution': <int, int>{},
        'masteryRate': 0.0,
      };
    }

    final mastered = _allFlashcards.where((c) => c.level >= 4).length;
    final learning = _allFlashcards.where((c) => c.level > 0 && c.level < 4).length;
    final newCards = _allFlashcards.where((c) => c.level == 0).length;

    // Seviye dağılımı
    final levelDist = <int, int>{};
    for (final card in _allFlashcards) {
      levelDist[card.level] = (levelDist[card.level] ?? 0) + 1;
    }

    return {
      'total': total,
      'mastered': mastered,
      'learning': learning,
      'newCards': newCards,
      'dueNow': _dueFlashcards.length,
      'levelDistribution': levelDist,
      'masteryRate': total > 0 ? (mastered / total * 100) : 0.0,
    };
  }
}
