import 'package:flutter/foundation.dart';

import '../data/products.dart';
import '../models/product.dart';

class ShopProvider extends ChangeNotifier {
  final List<Product> _products = List.of(kProducts);
  final Map<int, int> _cart = {};
  final Set<int> _liked = {};

  List<Product> get products => List.unmodifiable(_products);

  List<Product> byCategory(String categoryId) =>
      _products.where((p) => p.categoryId == categoryId).toList();

  bool inCart(Product product) => _cart.containsKey(product.id);

  int quantityOf(Product product) => _cart[product.id] ?? 0;

  int get cartCount => _cart.length;

  int get cartItemsTotal => _cart.values.fold(0, (sum, q) => sum + q);

  List<CartLine> get cartLines => _cart.entries
      .map(
        (e) => CartLine(
          product: _products.firstWhere((p) => p.id == e.key),
          quantity: e.value,
        ),
      )
      .toList();

  double get total => cartLines.fold(0, (sum, line) => sum + line.total);

  void addToCart(Product product) {
    _cart[product.id] = (_cart[product.id] ?? 0) + 1;
    notifyListeners();
  }

  void removeFromCart(Product product) {
    _cart.remove(product.id);
    notifyListeners();
  }

  void toggleCart(Product product) {
    if (inCart(product)) {
      removeFromCart(product);
    } else {
      addToCart(product);
    }
  }

  void increment(Product product) => addToCart(product);

  void decrement(Product product) {
    final quantity = quantityOf(product);
    if (quantity <= 1) {
      _cart.remove(product.id);
    } else {
      _cart[product.id] = quantity - 1;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  bool isLiked(Product product) => _liked.contains(product.id);

  List<Product> get likedProducts =>
      _products.where((p) => _liked.contains(p.id)).toList();

  void toggleLike(Product product) {
    if (!_liked.remove(product.id)) _liked.add(product.id);
    notifyListeners();
  }

  void clearLikes() {
    _liked.clear();
    notifyListeners();
  }
}
