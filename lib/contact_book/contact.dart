import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ContactCategory { family, friends, work, other }

class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.category = ContactCategory.other,
    this.favorite = false,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final ContactCategory category;
  final bool favorite;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  String get firstLetter {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '#' : trimmed[0].toUpperCase();
  }

  Contact copyWith({bool? favorite}) {
    return Contact(
      id: id,
      name: name,
      phone: phone,
      email: email,
      category: category,
      favorite: favorite ?? this.favorite,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'category': category.name,
    'favorite': favorite,
  };

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String? ?? '',
      category: ContactCategory.values.byName(
        json['category'] as String? ?? 'other',
      ),
      favorite: json['favorite'] as bool? ?? false,
    );
  }
}

String _digits(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

class ContactStore extends ChangeNotifier {
  static const _key = 'contact_book';

  static const sample = [
    Contact(
      id: 's1',
      name: 'Onam',
      phone: '+998 90 123 45 67',
      category: ContactCategory.family,
      favorite: true,
    ),
    Contact(
      id: 's2',
      name: 'Akbar Karimov',
      phone: '+998 91 234 56 78',
      email: 'akbar@mail.uz',
      category: ContactCategory.friends,
    ),
    Contact(
      id: 's3',
      name: 'Dilnoza Rahimova',
      phone: '+998 93 345 67 89',
      email: 'dilnoza@company.uz',
      category: ContactCategory.work,
      favorite: true,
    ),
    Contact(
      id: 's4',
      name: 'Bobur Aliyev',
      phone: '+998 94 456 78 90',
      category: ContactCategory.friends,
    ),
    Contact(
      id: 's5',
      name: 'Sardor Toshmatov',
      phone: '+998 95 567 89 01',
      email: 'sardor@company.uz',
      category: ContactCategory.work,
    ),
    Contact(
      id: 's6',
      name: 'Malika opa',
      phone: '+998 97 678 90 12',
      category: ContactCategory.family,
    ),
    Contact(
      id: 's7',
      name: 'Usta Rustam',
      phone: '+998 99 789 01 23',
      category: ContactCategory.other,
    ),
  ];

  final List<Contact> _contacts = [];
  bool loaded = false;
  String query = '';
  ContactCategory? category;
  bool favoritesOnly = false;

  static String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  int get total => _contacts.length;

  int get favoriteCount => _contacts.where((c) => c.favorite).length;

  int countOf(ContactCategory value) =>
      _contacts.where((c) => c.category == value).length;

  bool get isFiltering =>
      query.trim().isNotEmpty || category != null || favoritesOnly;

  bool matches(Contact contact) {
    if (favoritesOnly && !contact.favorite) return false;
    if (category != null && contact.category != category) return false;
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return true;
    if (contact.name.toLowerCase().contains(text)) return true;
    if (contact.email.toLowerCase().contains(text)) return true;
    final digits = _digits(text);
    return digits.isNotEmpty && _digits(contact.phone).contains(digits);
  }

  List<Contact> get visible {
    return _contacts.where(matches).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    _contacts.clear();
    if (raw == null) {
      _contacts.addAll(sample);
    } else {
      final data = jsonDecode(raw) as List<dynamic>;
      _contacts.addAll(
        data.map((e) => Contact.fromJson(e as Map<String, dynamic>)),
      );
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final data = _contacts.map((c) => c.toJson()).toList();
    await prefs.setString(_key, jsonEncode(data));
  }

  void add(Contact contact) {
    _contacts.add(contact);
    _save();
  }

  void update(Contact contact) {
    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index == -1) return;
    _contacts[index] = contact;
    _save();
  }

  void toggleFavorite(Contact contact) {
    update(contact.copyWith(favorite: !contact.favorite));
  }

  int remove(Contact contact) {
    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts.removeAt(index);
      _save();
    }
    return index;
  }

  void restore(int index, Contact contact) {
    _contacts.insert(index.clamp(0, _contacts.length), contact);
    _save();
  }

  void search(String value) {
    query = value;
    notifyListeners();
  }

  void showAll() {
    category = null;
    favoritesOnly = false;
    notifyListeners();
  }

  void showFavorites() {
    category = null;
    favoritesOnly = true;
    notifyListeners();
  }

  void showCategory(ContactCategory value) {
    category = value;
    favoritesOnly = false;
    notifyListeners();
  }
}
