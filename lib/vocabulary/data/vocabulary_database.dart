import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'word.dart';

class DuplicateWordException implements Exception {
  const DuplicateWordException(this.english);

  final String english;

  @override
  String toString() => '"$english" so\'zi lug\'atda allaqachon bor';
}

class VocabularyDatabase {
  VocabularyDatabase._(this._db);

  static const fileName = 'my_vocabulary.db';
  static const _version = 1;
  static const learnedStreak = 3;

  final Database _db;

  static Future<VocabularyDatabase> open({
    DatabaseFactory? factory,
    String? path,
    bool seed = true,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath =
        path ?? p.join(await dbFactory.getDatabasesPath(), fileName);
    final db = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _version,
        onCreate: (db, version) => _create(db, seed),
      ),
    );
    return VocabularyDatabase._(db);
  }

  static Future<void> _create(Database db, bool seed) async {
    await db.execute('''
      CREATE TABLE words (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        english TEXT NOT NULL,
        uzbek TEXT NOT NULL,
        transcription TEXT NOT NULL DEFAULT '',
        example TEXT NOT NULL DEFAULT '',
        category TEXT NOT NULL DEFAULT 'Umumiy',
        is_learned INTEGER NOT NULL DEFAULT 0,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        streak INTEGER NOT NULL DEFAULT 0,
        correct_count INTEGER NOT NULL DEFAULT 0,
        wrong_count INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        last_reviewed_at TEXT
      )
    ''');
    await db.execute(
      'CREATE UNIQUE INDEX idx_words_english ON words (english COLLATE NOCASE)',
    );
    await db.execute('CREATE INDEX idx_words_category ON words (category)');
    await db.execute('''
      CREATE TABLE quiz_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taken_at TEXT NOT NULL,
        mode TEXT NOT NULL,
        total INTEGER NOT NULL,
        correct INTEGER NOT NULL
      )
    ''');
    if (!seed) return;
    final batch = db.batch();
    final now = DateTime.now();
    for (final word in _seedWords) {
      batch.insert('words', {
        'english': word.$1,
        'transcription': word.$2,
        'uzbek': word.$3,
        'example': word.$4,
        'category': word.$5,
        'created_at': now.toIso8601String(),
      });
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() => _db.close();

  Future<int> insertWord(Word word) async {
    try {
      return await _db.insert('words', word.toMap()..remove('id'));
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicateWordException(word.english);
      }
      rethrow;
    }
  }

  Future<void> updateWord(Word word) async {
    try {
      await _db.update(
        'words',
        word.toMap(),
        where: 'id = ?',
        whereArgs: [word.id],
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicateWordException(word.english);
      }
      rethrow;
    }
  }

  Future<void> deleteWord(int id) async {
    await _db.delete('words', where: 'id = ?', whereArgs: [id]);
  }

  Future<Word?> getWord(int id) async {
    final rows = await _db.query('words', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Word.fromMap(rows.first);
  }

  Future<List<Word>> getWords({
    String query = '',
    String? category,
    WordFilter filter = WordFilter.all,
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    final text = query.trim();
    if (text.isNotEmpty) {
      where.add('(english LIKE ? OR uzbek LIKE ?)');
      args
        ..add('%$text%')
        ..add('%$text%');
    }
    if (category != null) {
      where.add('category = ?');
      args.add(category);
    }
    switch (filter) {
      case WordFilter.all:
        break;
      case WordFilter.learning:
        where.add('is_learned = 0');
      case WordFilter.learned:
        where.add('is_learned = 1');
      case WordFilter.favorite:
        where.add('is_favorite = 1');
    }
    final rows = await _db.query(
      'words',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'english COLLATE NOCASE',
    );
    return rows.map(Word.fromMap).toList();
  }

  Future<List<CategoryProgress>> categoryProgress() async {
    final rows = await _db.rawQuery('''
      SELECT category, COUNT(*) AS total, SUM(is_learned) AS learned
      FROM words
      GROUP BY category
      ORDER BY category COLLATE NOCASE
    ''');
    return rows
        .map(
          (row) => CategoryProgress(
            name: row['category'] as String,
            total: row['total'] as int,
            learned: (row['learned'] as int?) ?? 0,
          ),
        )
        .toList();
  }

  Future<void> setLearned(Word word, bool learned) async {
    await _db.update(
      'words',
      {'is_learned': learned ? 1 : 0, 'streak': learned ? learnedStreak : 0},
      where: 'id = ?',
      whereArgs: [word.id],
    );
  }

  Future<void> setFavorite(Word word, bool favorite) async {
    await _db.update(
      'words',
      {'is_favorite': favorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [word.id],
    );
  }

  Future<Word> recordAnswer(Word word, bool correct) async {
    final current = await getWord(word.id!) ?? word;
    final streak = correct ? current.streak + 1 : 0;
    final updated = current.copyWith(
      streak: streak,
      isLearned: correct ? current.isLearned || streak >= learnedStreak : false,
      correctCount: current.correctCount + (correct ? 1 : 0),
      wrongCount: current.wrongCount + (correct ? 0 : 1),
      lastReviewedAt: DateTime.now(),
    );
    await _db.update(
      'words',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [word.id],
    );
    return updated;
  }

  Future<List<Word>> studyWords({int limit = 10, String? category}) async {
    final rows = await _db.query(
      'words',
      where: category == null ? null : 'category = ?',
      whereArgs: category == null ? null : [category],
      orderBy: 'is_learned ASC, RANDOM()',
      limit: limit,
    );
    return rows.map(Word.fromMap).toList();
  }

  Future<List<String>> wrongOptions(Word word, {int count = 3}) async {
    final rows = await _db.rawQuery(
      'SELECT DISTINCT uzbek FROM words WHERE id != ? AND uzbek != ? '
      'ORDER BY RANDOM() LIMIT ?',
      [word.id, word.uzbek, count],
    );
    return rows.map((row) => row['uzbek'] as String).toList();
  }

  Future<void> insertResult(QuizResult result) async {
    await _db.insert('quiz_results', result.toMap()..remove('id'));
  }

  Future<List<QuizResult>> results({int limit = 10}) async {
    final rows = await _db.query(
      'quiz_results',
      orderBy: 'taken_at DESC',
      limit: limit,
    );
    return rows.map(QuizResult.fromMap).toList();
  }

  Future<VocabularyStats> stats() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).toIso8601String();
    final rows = await _db.rawQuery(
      '''
      SELECT COUNT(*) AS total,
             SUM(is_learned) AS learned,
             SUM(is_favorite) AS favorites,
             SUM(correct_count) AS correct,
             SUM(wrong_count) AS wrong,
             SUM(CASE WHEN last_reviewed_at >= ? THEN 1 ELSE 0 END) AS today
      FROM words
      ''',
      [today],
    );
    final row = rows.first;
    int read(String key) => (row[key] as int?) ?? 0;
    return VocabularyStats(
      total: read('total'),
      learned: read('learned'),
      favorites: read('favorites'),
      correct: read('correct'),
      wrong: read('wrong'),
      reviewedToday: read('today'),
    );
  }
}

const _seedWords = <(String, String, String, String, String)>[
  ('apple', '/ˈæp.əl/', 'olma', 'I eat an apple every day.', 'Ovqat'),
  ('bread', '/bred/', 'non', 'Fresh bread smells great.', 'Ovqat'),
  ('water', '/ˈwɔː.tər/', 'suv', 'Drink more water.', 'Ovqat'),
  ('breakfast', '/ˈbrek.fəst/', 'nonushta', 'Breakfast is ready.', 'Ovqat'),
  ('family', '/ˈfæm.əl.i/', 'oila', 'My family is big.', 'Kundalik'),
  ('friend', '/frend/', "do'st", 'She is my best friend.', 'Kundalik'),
  ('house', '/haʊs/', 'uy', 'They live in a small house.', 'Kundalik'),
  ('morning', '/ˈmɔː.nɪŋ/', 'ertalab', 'I run every morning.', 'Kundalik'),
  ('ticket', '/ˈtɪk.ɪt/', 'chipta', 'I bought a train ticket.', 'Sayohat'),
  ('airport', '/ˈeə.pɔːt/', 'aeroport', 'We arrived at the airport.', 'Sayohat'),
  ('luggage', '/ˈlʌɡ.ɪdʒ/', 'yuk', 'My luggage is heavy.', 'Sayohat'),
  ('journey', '/ˈdʒɜː.ni/', 'safar', 'Have a nice journey!', 'Sayohat'),
  ('meeting', '/ˈmiː.tɪŋ/', 'uchrashuv', 'The meeting starts at ten.', 'Ish'),
  ('salary', '/ˈsæl.ər.i/', 'maosh', 'He got a higher salary.', 'Ish'),
  ('deadline', '/ˈded.laɪn/', 'muddat', 'The deadline is Friday.', 'Ish'),
  ('colleague', '/ˈkɒl.iːɡ/', 'hamkasb', 'My colleague helped me.', 'Ish'),
  ('keyboard', '/ˈkiː.bɔːd/', 'klaviatura', 'This keyboard is quiet.', 'IT'),
  ('database', '/ˈdeɪ.tə.beɪs/', "ma'lumotlar bazasi", 'SQLite is a database.', 'IT'),
  ('screen', '/skriːn/', 'ekran', 'The screen is too bright.', 'IT'),
  ('download', '/ˌdaʊnˈləʊd/', 'yuklab olish', 'Download the file.', 'IT'),
];
