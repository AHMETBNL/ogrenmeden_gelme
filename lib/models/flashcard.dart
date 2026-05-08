class Flashcard {
  final int? id;
  final String question;
  final String answer;
  final int level;
  final DateTime nextReviewTime;
  final DateTime createdAt;
  final int totalReviews;
  final int correctReviews;

  Flashcard({
    this.id,
    required this.question,
    required this.answer,
    this.level = 0,
    required this.nextReviewTime,
    required this.createdAt,
    this.totalReviews = 0,
    this.correctReviews = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'level': level,
      'nextReviewTime': nextReviewTime.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'totalReviews': totalReviews,
      'correctReviews': correctReviews,
    };
  }

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'],
      question: map['question'],
      answer: map['answer'],
      level: map['level'],
      nextReviewTime: DateTime.parse(map['nextReviewTime']),
      createdAt: DateTime.parse(map['createdAt']),
      totalReviews: map['totalReviews'] ?? 0,
      correctReviews: map['correctReviews'] ?? 0,
    );
  }

  Flashcard copyWith({
    int? id,
    String? question,
    String? answer,
    int? level,
    DateTime? nextReviewTime,
    DateTime? createdAt,
    int? totalReviews,
    int? correctReviews,
  }) {
    return Flashcard(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      level: level ?? this.level,
      nextReviewTime: nextReviewTime ?? this.nextReviewTime,
      createdAt: createdAt ?? this.createdAt,
      totalReviews: totalReviews ?? this.totalReviews,
      correctReviews: correctReviews ?? this.correctReviews,
    );
  }
}
