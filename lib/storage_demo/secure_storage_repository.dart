import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'book_storage.dart';
import 'models.dart';

class SecureStorageRepository implements BookStorage {
  SecureStorageRepository([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _bookPrefix = 'book:';
  static const _profileKey = 'profile';
  static const _listKey = 'favorite_books';

  final FlutterSecureStorage _storage;

  @override
  String get title => 'Secure Storage';

  @override
  Future<void> init() async {}

  String _key(int id) => '$_bookPrefix$id';

  @override
  Future<void> create(Book book) {
    return _storage.write(key: _key(book.id), value: jsonEncode(book.toJson()));
  }

  @override
  Future<List<Book>> readAll() async {
    final all = await _storage.readAll();
    final books = all.entries
        .where((entry) => entry.key.startsWith(_bookPrefix))
        .map((entry) => Book.fromJson(jsonDecode(entry.value)))
        .toList();
    books.sort((a, b) => a.id.compareTo(b.id));
    return books;
  }

  @override
  Future<Book?> read(int id) async {
    final raw = await _storage.read(key: _key(id));
    return raw == null ? null : Book.fromJson(jsonDecode(raw));
  }

  @override
  Future<void> update(Book book) => create(book);

  @override
  Future<void> delete(int id) => _storage.delete(key: _key(id));

  @override
  Future<void> saveProfile(Profile profile) {
    return _storage.write(
      key: _profileKey,
      value: jsonEncode(profile.toJson()),
    );
  }

  @override
  Future<Profile?> readProfile() async {
    final raw = await _storage.read(key: _profileKey);
    return raw == null ? null : Profile.fromJson(jsonDecode(raw));
  }

  @override
  Future<void> saveBookList(List<Book> books) {
    final data = books.map((book) => book.toJson()).toList();
    return _storage.write(key: _listKey, value: jsonEncode(data));
  }

  @override
  Future<List<Book>> readBookList() async {
    final raw = await _storage.read(key: _listKey);
    if (raw == null) return [];
    final data = jsonDecode(raw) as List<dynamic>;
    return data.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
  }
}
