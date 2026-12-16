class Category {
  const Category({required this.id, required this.title, required this.emoji});

  final String id;
  final String title;
  final String emoji;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.image,
    required this.price,
    this.discountPercent = 0,
  });

  final int id;
  final String name;
  final String categoryId;
  final String image;
  final int price;
  final double discountPercent;

  bool get hasDiscount => discountPercent > 0;

  double get finalPrice => price * (1 - discountPercent / 100);
}

class CartLine {
  const CartLine({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get total => product.finalPrice * quantity;
}
