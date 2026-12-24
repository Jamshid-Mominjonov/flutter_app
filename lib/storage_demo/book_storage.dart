import 'models.dart';

abstract interface class BookStorage {
  String get title;

  Future<void> init();

  Future<void> create(Book book);

  Future<List<Book>> readAll();

  Future<Book?> read(int id);

  Future<void> update(Book book);

  Future<void> delete(int id);

  Future<void> saveProfile(Profile profile);

  Future<Profile?> readProfile();

  Future<void> saveBookList(List<Book> books);

  Future<List<Book>> readBookList();
}
