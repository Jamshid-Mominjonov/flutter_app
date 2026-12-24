enum WordFilter { all, learning, learned, favorite }

class Word {
  const Word({
    this.id,
    required this.english,
    required this.uzbek,
    this.transcription = '',
    this.example = '',
    this.category = 'Umumiy',
    this.isLearned = false,
    this.isFavorite = false,
    this.streak = 0,
    this.correctCount = 0,
    this.wrongCount = 0,
    required this.createdAt,
    this.lastReviewedAt,
  });

  final int? id;
  final String english;
  final String uzbek;
  final String transcription;
  final String example;
  final String category;
  final bool isLearned;
  final bool isFavorite;
  final int streak;
  final int correctCount;
  final int wrongCount;
  final DateTime createdAt;
  final DateTime? lastReviewedAt;

  int get attempts => correctCount + wrongCount;

  double get accuracy => attempts == 0 ? 0 : correctCount / attempts;

  Word copyWith({
    int? id,
    String? english,
    String? uzbek,
    String? transcription,
    String? example,
    String? category,
    bool? isLearned,
    bool? isFavorite,
    int? streak,
    int? correctCount,
    int? wrongCount,
    DateTime? lastReviewedAt,
  }) {
    return Word(
      id: id ?? this.id,
      english: english ?? this.english,
      uzbek: uzbek ?? this.uzbek,
      transcription: transcription ?? this.transcription,
      example: example ?? this.example,
      category: category ?? this.category,
      isLearned: isLearned ?? this.isLearned,
      isFavorite: isFavorite ?? this.isFavorite,
      streak: streak ?? this.streak,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      createdAt: createdAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'english': english,
    'uzbek': uzbek,
    'transcription': transcription,
    'example': example,
    'category': category,
    'is_learned': isLearned ? 1 : 0,
    'is_favorite': isFavorite ? 1 : 0,
    'streak': streak,
    'correct_count': correctCount,
    'wrong_count': wrongCount,
    'created_at': createdAt.toIso8601String(),
    'last_reviewed_at': lastReviewedAt?.toIso8601String(),
  };

  factory Word.fromMap(Map<String, Object?> map) {
    final reviewed = map['last_reviewed_at'] as String?;
    return Word(
      id: map['id'] as int,
      english: map['english'] as String,
      uzbek: map['uzbek'] as String,
      transcription: map['transcription'] as String? ?? '',
      example: map['example'] as String? ?? '',
      category: map['category'] as String? ?? 'Umumiy',
      isLearned: map['is_learned'] == 1,
      isFavorite: map['is_favorite'] == 1,
      streak: map['streak'] as int? ?? 0,
      correctCount: map['correct_count'] as int? ?? 0,
      wrongCount: map['wrong_count'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      lastReviewedAt: reviewed == null ? null : DateTime.parse(reviewed),
    );
  }
}

class CategoryProgress {
  const CategoryProgress({
    required this.name,
    required this.total,
    required this.learned,
  });

  final String name;
  final int total;
  final int learned;

  double get rate => total == 0 ? 0 : learned / total;
}

class QuizResult {
  const QuizResult({
    this.id,
    required this.takenAt,
    required this.mode,
    required this.total,
    required this.correct,
  });

  final int? id;
  final DateTime takenAt;
  final String mode;
  final int total;
  final int correct;

  double get rate => total == 0 ? 0 : correct / total;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'taken_at': takenAt.toIso8601String(),
    'mode': mode,
    'total': total,
    'correct': correct,
  };

  factory QuizResult.fromMap(Map<String, Object?> map) => QuizResult(
    id: map['id'] as int,
    takenAt: DateTime.parse(map['taken_at'] as String),
    mode: map['mode'] as String,
    total: map['total'] as int,
    correct: map['correct'] as int,
  );
}

class VocabularyStats {
  const VocabularyStats({
    required this.total,
    required this.learned,
    required this.favorites,
    required this.correct,
    required this.wrong,
    required this.reviewedToday,
  });

  const VocabularyStats.empty()
    : total = 0,
      learned = 0,
      favorites = 0,
      correct = 0,
      wrong = 0,
      reviewedToday = 0;

  final int total;
  final int learned;
  final int favorites;
  final int correct;
  final int wrong;
  final int reviewedToday;

  int get learning => total - learned;

  double get learnedRate => total == 0 ? 0 : learned / total;

  double get accuracy =>
      correct + wrong == 0 ? 0 : correct / (correct + wrong);
}
