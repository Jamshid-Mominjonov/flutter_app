import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:task/vocabulary/data/vocabulary_database.dart';
import 'package:task/vocabulary/data/word.dart';

void main() {
  late VocabularyDatabase db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await VocabularyDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  Word newWord(String english, String uzbek) =>
      Word(english: english, uzbek: uzbek, createdAt: DateTime.now());

  test('Seed words and categories are created', () async {
    expect((await db.getWords()).length, 20);
    expect((await db.categoryProgress()).length, 5);
  });

  test('CRUD and search', () async {
    final id = await db.insertWord(newWord('river', 'daryo'));
    final word = await db.getWord(id);
    expect(word?.uzbek, 'daryo');

    await expectLater(
      db.insertWord(newWord('River', 'daryo')),
      throwsA(isA<DuplicateWordException>()),
    );

    await db.updateWord(
      word!.copyWith(uzbek: 'katta daryo', category: 'Tabiat'),
    );
    expect((await db.getWord(id))?.category, 'Tabiat');

    expect((await db.getWords(query: 'riv')).single.english, 'river');
    expect((await db.getWords(query: 'olma')).single.english, 'apple');
    expect((await db.getWords(category: 'IT')).length, 4);

    await db.deleteWord(id);
    expect(await db.getWord(id), isNull);
  });

  test('Three correct answers in a row mark a word as learned', () async {
    final word = (await db.getWords(query: 'apple')).single;
    await db.recordAnswer(word, true);
    await db.recordAnswer(word, true);
    var current = await db.recordAnswer(word, true);
    expect(current.isLearned, isTrue);
    expect((await db.getWords(filter: WordFilter.learned)).length, 1);

    current = await db.recordAnswer(word, false);
    expect(current.isLearned, isFalse);
    expect(current.streak, 0);
    expect(current.correctCount, 3);
    expect(current.wrongCount, 1);
  });

  test('Statistics and quiz history', () async {
    final word = (await db.getWords(query: 'bread')).single;
    await db.setFavorite(word, true);
    await db.setLearned(word, true);
    await db.recordAnswer(word, true);
    await db.insertResult(
      QuizResult(takenAt: DateTime.now(), mode: 'Test', total: 10, correct: 7),
    );

    final stats = await db.stats();
    expect(stats.total, 20);
    expect(stats.learned, 1);
    expect(stats.favorites, 1);
    expect(stats.reviewedToday, 1);
    expect((await db.results()).single.rate, 0.7);
    expect((await db.wrongOptions(word)).length, 3);
  });
}
