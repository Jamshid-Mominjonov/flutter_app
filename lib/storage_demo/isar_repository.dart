import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'book_storage.dart';
import 'isar_entities.dart';
import 'models.dart';

class IsarRepository implements BookStorage {
  static const _name = 'storage_demo';

  late Isar _isar;

  @override
  String get title => 'Isar';

  @override
  Future<void> init() async {
    final opened = Isar.getInstance(_name);
    if (opened != null) {
      _isar = opened;
      return;
    }
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [IsarBookSchema, IsarProfileSchema, IsarBookListSchema],
      directory: dir.path,
      name: _name,
    );
  }

  IsarBook _toEntity(Book book) => IsarBook()
    ..id = book.id
    ..title = book.title
    ..author = book.author
    ..year = book.year;

  Book _toBook(IsarBook entity) => Book(
    id: entity.id,
    title: entity.title,
    author: entity.author,
    year: entity.year,
  );

  @override
  Future<void> create(Book book) async {
    await _isar.writeTxn(() => _isar.isarBooks.put(_toEntity(book)));
  }

  @override
  Future<List<Book>> readAll() async {
    final entities = await _isar.isarBooks.where().findAll();
    return entities.map(_toBook).toList();
  }

  @override
  Future<Book?> read(int id) async {
    final entity = await _isar.isarBooks.get(id);
    return entity == null ? null : _toBook(entity);
  }

  @override
  Future<void> update(Book book) => create(book);

  @override
  Future<void> delete(int id) async {
    await _isar.writeTxn(() => _isar.isarBooks.delete(id));
  }

  @override
  Future<void> saveProfile(Profile profile) async {
    final entity = IsarProfile()
      ..name = profile.name
      ..email = profile.email
      ..isPremium = profile.isPremium;
    await _isar.writeTxn(() => _isar.isarProfiles.put(entity));
  }

  @override
  Future<Profile?> readProfile() async {
    final entity = await _isar.isarProfiles.get(1);
    if (entity == null) return null;
    return Profile(
      name: entity.name,
      email: entity.email,
      isPremium: entity.isPremium,
    );
  }

  @override
  Future<void> saveBookList(List<Book> books) async {
    final entity = IsarBookList()
      ..books = books
          .map(
            (book) => EmbeddedBook()
              ..bookId = book.id
              ..title = book.title
              ..author = book.author
              ..year = book.year,
          )
          .toList();
    await _isar.writeTxn(() => _isar.isarBookLists.put(entity));
  }

  @override
  Future<List<Book>> readBookList() async {
    final entity = await _isar.isarBookLists.get(1);
    if (entity == null) return [];
    return entity.books
        .map(
          (e) => Book(id: e.bookId, title: e.title, author: e.author, year: e.year),
        )
        .toList();
  }
}
