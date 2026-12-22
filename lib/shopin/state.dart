import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class LocaleController extends ValueNotifier<Locale?> {
  LocaleController() : super(null);

  void use(Locale? locale) => value = locale;
}

final LocaleController localeController = LocaleController();

enum ProductCategory { furniture, electronic, fashion, sport }

enum ProductId { orangeChair, bicycle, speaker, backpack, tableLamp, headphones }

class Product {
  const Product({
    required this.id,
    required this.category,
    required this.emoji,
    required this.price,
    required this.color,
    required this.rating,
    required this.reviewCount,
    this.isNew = false,
  });

  final ProductId id;
  final ProductCategory category;
  final String emoji;
  final double price;
  final Color color;
  final int rating;
  final int reviewCount;
  final bool isNew;
}

const List<Product> kProducts = [
  Product(
    id: ProductId.orangeChair,
    category: ProductCategory.furniture,
    emoji: '🪑',
    price: 879,
    color: Color(0xFFD6F0FB),
    rating: 4,
    reviewCount: 45,
    isNew: true,
  ),
  Product(
    id: ProductId.bicycle,
    category: ProductCategory.sport,
    emoji: '🚲',
    price: 2600,
    color: Color(0xFFFDE3D5),
    rating: 5,
    reviewCount: 18,
    isNew: true,
  ),
  Product(
    id: ProductId.speaker,
    category: ProductCategory.electronic,
    emoji: '🔊',
    price: 149,
    color: Color(0xFFFDEBC2),
    rating: 4,
    reviewCount: 32,
  ),
  Product(
    id: ProductId.backpack,
    category: ProductCategory.fashion,
    emoji: '🎒',
    price: 71,
    color: Color(0xFFE3F7F6),
    rating: 5,
    reviewCount: 27,
    isNew: true,
  ),
  Product(
    id: ProductId.tableLamp,
    category: ProductCategory.furniture,
    emoji: '🪔',
    price: 129,
    color: Color(0xFFFDE3D5),
    rating: 4,
    reviewCount: 9,
  ),
  Product(
    id: ProductId.headphones,
    category: ProductCategory.electronic,
    emoji: '🎧',
    price: 199,
    color: Color(0xFFE6F4EA),
    rating: 5,
    reviewCount: 61,
  ),
];

extension ProductText on Product {
  String name(AppLocalizations l10n) {
    switch (id) {
      case ProductId.orangeChair:
        return l10n.productOrangeChair;
      case ProductId.bicycle:
        return l10n.productBicycle;
      case ProductId.speaker:
        return l10n.productSpeaker;
      case ProductId.backpack:
        return l10n.productBackpack;
      case ProductId.tableLamp:
        return l10n.productTableLamp;
      case ProductId.headphones:
        return l10n.productHeadphones;
    }
  }

  String categoryName(AppLocalizations l10n) => category.label(l10n);
}

extension CategoryText on ProductCategory {
  String label(AppLocalizations l10n) {
    switch (this) {
      case ProductCategory.furniture:
        return l10n.categoryFurniture;
      case ProductCategory.electronic:
        return l10n.categoryElectronic;
      case ProductCategory.fashion:
        return l10n.categoryFashion;
      case ProductCategory.sport:
        return l10n.categorySport;
    }
  }
}

class Review {
  const Review(this.author, this.avatar, this.rating, this.date, this.title, this.text);

  final String author;
  final String avatar;
  final int rating;
  final DateTime date;
  final String title;
  final String text;
}

final List<Review> kReviews = [
  Review('Jessie Phelps', '👩🏼', 5, DateTime(2024, 1, 10), 'Great chair',
      'Recommend to friends and family, so comfortable. Sturdy and durable.'),
  Review('Larry May', '👨🏻', 5, DateTime(2023, 12, 14), 'Love new chairs',
      'Very happy with my new chair. This is a great addition to my office.'),
  Review('Bradley Parks', '🧔🏽', 4, DateTime(2023, 12, 3), 'Place to relax',
      'Well worth the long wait for delivery. Very sturdy and comfortable.'),
  Review('Jackson Rogers', '👨🏾', 4, DateTime(2023, 11, 12), 'Worth it',
      'Went great with our decor. Perfect comfort and easy to clean.'),
];

class CartItem {
  CartItem(this.product, {this.quantity = 1});

  final Product product;
  int quantity;

  double get total => product.price * quantity;
}

enum PaymentType { paypal, mastercard, visa }

class ShippingAddress {
  const ShippingAddress({
    required this.countryCode,
    required this.city,
    required this.postcode,
    required this.street,
  });

  final String countryCode;
  final String city;
  final String postcode;
  final String street;
}

class PaymentInfo {
  const PaymentInfo({
    required this.type,
    required this.holder,
    required this.last4,
  });

  final PaymentType type;
  final String holder;
  final String last4;
}

class ShopState extends ChangeNotifier {
  final List<CartItem> cart = [];
  ShippingAddress? address;
  PaymentInfo? payment;
  bool signedIn = false;
  String userName = '';

  final Map<String, ({String name, String password})> _users = {
    'demo@shopin.com': (name: 'Demo', password: '123456'),
  };

  int get count => cart.fold(0, (sum, item) => sum + item.quantity);
  double get total => cart.fold(0, (sum, item) => sum + item.total);

  void add(Product product) {
    final existing = cart.where((i) => i.product.id == product.id);
    if (existing.isEmpty) {
      cart.add(CartItem(product));
    } else {
      existing.first.quantity++;
    }
    notifyListeners();
  }

  void changeQuantity(CartItem item, int delta) {
    item.quantity = (item.quantity + delta).clamp(1, 99);
    notifyListeners();
  }

  void remove(CartItem item) {
    cart.remove(item);
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  bool signIn(String email, String password) {
    final user = _users[email.trim().toLowerCase()];
    if (user == null || user.password != password) return false;
    signedIn = true;
    userName = user.name;
    notifyListeners();
    return true;
  }

  void signInWithFacebook() {
    signedIn = true;
    userName = 'Facebook';
    notifyListeners();
  }

  bool emailTaken(String email) =>
      _users.containsKey(email.trim().toLowerCase());

  void signUp(String name, String email, String password) {
    _users[email.trim().toLowerCase()] = (name: name.trim(), password: password);
    notifyListeners();
  }

  void resetPassword(String email, String password) {
    final key = email.trim().toLowerCase();
    final user = _users[key];
    if (user != null) _users[key] = (name: user.name, password: password);
  }
}

final ShopState shop = ShopState();
