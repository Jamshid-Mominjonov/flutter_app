import 'package:flutter/foundation.dart';

import '../data/vocabulary_database.dart';
import '../data/word.dart';

class VocabularyController extends ChangeNotifier {
  VocabularyController(this._db);

  final VocabularyDatabase _db;

  bool loading = true;
  List<Word> words = [];
  List<CategoryProgress> categories = [];
  List<QuizResult> history = [];
  VocabularyStats stats = const VocabularyStats.empty();
  String query = '';
  String? category;
  WordFilter filter = WordFilter.all;

  List<String> get categoryNames => categories.map((c) => c.name).toList();

  Future<void> load() => refresh();

  Future<void> refresh() async {
    final results = await Future.wait([
      _db.getWords(query: query, category: category, filter: filter),
      _db.categoryProgress(),
      _db.results(),
      _db.stats(),
    ]);
    words = results[0] as List<Word>;
    categories = results[1] as List<CategoryProgress>;
    history = results[2] as List<QuizResult>;
    stats = results[3] as VocabularyStats;
    if (category != null && !categoryNames.contains(category)) {
      category = null;
      words = await _db.getWords(query: query, filter: filter);
    }
    loading = false;
    notifyListeners();
  }

  Future<void> search(String value) {
    query = value;
    return refresh();
  }

  Future<void> selectCategory(String? value) {
    category = value;
    return refresh();
  }

  Future<void> setFilter(WordFilter value) {
    filter = value;
    return refresh();
  }

  Future<String?> saveWord(Word word) async {
    try {
      if (word.id == null) {
        await _db.insertWord(word);
      } else {
        await _db.updateWord(word);
      }
      await refresh();
      return null;
    } on DuplicateWordException catch (e) {
      return e.toString();
    }
  }

  Future<void> deleteWord(Word word) async {
    await _db.deleteWord(word.id!);
    await refresh();
  }

  Future<void> restoreWord(Word word) async {
    await _db.insertWord(word.copyWith());
    await refresh();
  }

  Future<void> toggleLearned(Word word) async {
    await _db.setLearned(word, !word.isLearned);
    await refresh();
  }

  Future<void> toggleFavorite(Word word) async {
    await _db.setFavorite(word, !word.isFavorite);
    await refresh();
  }

  Future<Word?> getWord(int id) => _db.getWord(id);

  Future<List<Word>> studyWords({int limit = 10, String? category}) {
    return _db.studyWords(limit: limit, category: category);
  }

  Future<List<String>> options(Word word) async {
    final wrong = await _db.wrongOptions(word);
    return [...wrong, word.uzbek]..shuffle();
  }

  Future<void> answer(Word word, bool correct) async {
    await _db.recordAnswer(word, correct);
  }

  Future<void> finishSession({
    required String mode,
    required int total,
    required int correct,
  }) async {
    if (total > 0) {
      await _db.insertResult(
        QuizResult(
          takenAt: DateTime.now(),
          mode: mode,
          total: total,
          correct: correct,
        ),
      );
    }
    await refresh();
  }
}
