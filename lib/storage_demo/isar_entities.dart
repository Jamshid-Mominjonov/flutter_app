import 'package:isar_community/isar.dart';

part 'isar_entities.g.dart';

@collection
class IsarBook {
  Id id = Isar.autoIncrement;
  late String title;
  late String author;
  late int year;
}

@collection
class IsarProfile {
  Id id = 1;
  late String name;
  late String email;
  late bool isPremium;
}

@collection
class IsarBookList {
  Id id = 1;
  List<EmbeddedBook> books = [];
}

@embedded
class EmbeddedBook {
  int bookId = 0;
  String title = '';
  String author = '';
  int year = 0;
}
