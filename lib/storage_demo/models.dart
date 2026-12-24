class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
  });

  final int id;
  final String title;
  final String author;
  final int year;

  Book copyWith({String? title, String? author, int? year}) {
    return Book(
      id: id,
      title: title ?? this.title,
      author: author ?? this.author,
      year: year ?? this.year,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'year': year,
  };

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    id: json['id'] as int,
    title: json['title'] as String,
    author: json['author'] as String,
    year: json['year'] as int,
  );

  @override
  String toString() => '$title — $author ($year)';
}

class Profile {
  const Profile({
    required this.name,
    required this.email,
    required this.isPremium,
  });

  final String name;
  final String email;
  final bool isPremium;

  Map<String, Object?> toJson() => {
    'name': name,
    'email': email,
    'isPremium': isPremium,
  };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    name: json['name'] as String,
    email: json['email'] as String,
    isPremium: json['isPremium'] as bool,
  );

  @override
  String toString() => '$name, $email, premium: ${isPremium ? 'ha' : "yo'q"}';
}
