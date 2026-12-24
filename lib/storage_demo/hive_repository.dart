import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'book_storage.dart';
import 'models.dart';

class BookAdapter extends TypeAdapter<Book> {
  @override
  final int typeId = 1;

  @override
  Book read(BinaryReader reader) {
    return Book(
      id: reader.readInt(),
      title: reader.readString(),
      author: reader.readString(),
      year: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Book obj) {
    writer
      ..writeInt(obj.id)
      ..writeString(obj.title)
      ..writeString(obj.author)
      ..writeInt(obj.year);
  }
}

class ProfileAdapter extends TypeAdapter<Profile> {
  @override
  final int typeId = 2;

  @override
  Profile read(BinaryReader reader) {
    return Profile(
      name: reader.readString(),
      email: reader.readString(),
      isPremium: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, Profile obj) {
    writer
      ..writeString(obj.name)
      ..writeString(obj.email)
      ..writeBool(obj.isPremium);
  }
}

class HiveRepository implements BookStorage {
  static bool _initialized = false;

  late Box<Book> _books;
  late Box<dynamic> _objects;

  @override
  String get title => 'Hive';

  @override
  Future<void> init() async {
    if (!_initialized) {
      await Hive.initFlutter('storage_demo');
      Hive
        ..registerAdapter(BookAdapter())
        ..registerAdapter(ProfileAdapter());
      _initialized = true;
    }
    _books = await Hive.openBox<Book>('books');
    _objects = await Hive.openBox<dynamic>('objects');
  }

  @override
  Future<void> create(Book book) => _books.put('${book.id}', book);

  @override
  Future<List<Book>> readAll() async {
    return _books.values.toList()..sort((a, b) => a.id.compareTo(b.id));
  }

  @override
  Future<Book?> read(int id) async => _books.get('$id');

  @override
  Future<void> update(Book book) => _books.put('${book.id}', book);

  @override
  Future<void> delete(int id) => _books.delete('$id');

  @override
  Future<void> saveProfile(Profile profile) => _objects.put('profile', profile);

  @override
  Future<Profile?> readProfile() async => _objects.get('profile') as Profile?;

  @override
  Future<void> saveBookList(List<Book> books) =>
      _objects.put('favorite_books', books);

  @override
  Future<List<Book>> readBookList() async {
    final list = _objects.get('favorite_books') as List<dynamic>?;
    return list?.cast<Book>() ?? [];
  }
}
