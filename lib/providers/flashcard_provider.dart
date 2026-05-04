import 'package:flutter/material.dart';
import '../models/flashcard.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';

class FlashcardProvider with ChangeNotifier {
  List<Flashcard> _allFlashcards = [];
  List<Flashcard> _dueFlashcards = [];

  List<Flashcard> get allFlashcards => _allFlashcards;
  List<Flashcard> get dueFlashcards => _dueFlashcards;

  FlashcardProvider() {
    loadFlashcards();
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
    await DatabaseHelper.instance.create(newCard);
    await loadFlashcards();
  }

  Future<void> updateFlashcard(Flashcard flashcard) async {
    await DatabaseHelper.instance.update(flashcard);
    await loadFlashcards();
  }

  Future<void> deleteFlashcard(int id) async {
    await DatabaseHelper.instance.delete(id);
    await NotificationService().cancelNotification(id);
    await loadFlashcards();
  }

  // Spaced Repetition Algoritması
  Future<void> reviewCard(Flashcard card, bool isRemembered) async {
    int newLevel = card.level;
    DateTime nextTime = DateTime.now();

    if (isRemembered) {
      newLevel++;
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
      // Unuttuysa başa dön
      newLevel = 0;
      nextTime = DateTime.now().add(const Duration(minutes: 5)); // 5 dk sonra tekrar sorsun
    }

    final updatedCard = card.copyWith(
      level: newLevel,
      nextReviewTime: nextTime,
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
}
