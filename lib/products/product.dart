class Product {
  const Product({
    required this.id,
    required this.title,
    this.description = '',
    this.category = '',
    this.price = 0,
    this.discountPercentage = 0,
    this.rating = 0,
    this.stock = 0,
    this.brand = '',
    this.thumbnail = '',
    this.images = const [],
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String thumbnail;
  final List<String> images;

  static double _toDouble(Object? value) => (value as num?)?.toDouble() ?? 0;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    category: json['category'] as String? ?? '',
    price: _toDouble(json['price']),
    discountPercentage: _toDouble(json['discountPercentage']),
    rating: _toDouble(json['rating']),
    stock: (json['stock'] as num?)?.toInt() ?? 0,
    brand: json['brand'] as String? ?? '',
    thumbnail: json['thumbnail'] as String? ?? '',
    images: (json['images'] as List<dynamic>? ?? []).cast<String>(),
  );

  Product merge(ProductInput input, {int? id}) => Product(
    id: id ?? this.id,
    title: input.title,
    description: input.description,
    category: input.category,
    price: input.price,
    discountPercentage: discountPercentage,
    rating: rating,
    stock: input.stock,
    brand: input.brand,
    thumbnail: thumbnail,
    images: images,
  );
}

class ProductInput {
  const ProductInput({
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.stock,
    required this.brand,
  });

  factory ProductInput.fromProduct(Product product) => ProductInput(
    title: product.title,
    description: product.description,
    category: product.category,
    price: product.price,
    stock: product.stock,
    brand: product.brand,
  );

  final String title;
  final String description;
  final String category;
  final double price;
  final int stock;
  final String brand;

  Map<String, Object?> toJson() => {
    'title': title,
    'description': description,
    'category': category,
    'price': price,
    'stock': stock,
    'brand': brand,
  };
}

class ProductPage {
  const ProductPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  factory ProductPage.fromJson(Map<String, dynamic> json) => ProductPage(
    products: (json['products'] as List<dynamic>)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList(),
    total: json['total'] as int,
    skip: json['skip'] as int,
    limit: json['limit'] as int,
  );
}
