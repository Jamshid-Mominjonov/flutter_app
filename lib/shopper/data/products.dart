import '../models/product.dart';

const List<Category> kCategories = [
  Category(id: 'fruit', title: 'Fruit', emoji: '🍇'),
  Category(id: 'drinks', title: 'Drinks', emoji: '🍹'),
  Category(id: 'dessert', title: 'Dessert', emoji: '🍨'),
];

const String _path = 'assets/images/shopper';

const List<Product> kProducts = [
  Product(
    id: 1,
    name: 'Apple Uz Garden',
    categoryId: 'fruit',
    image: '$_path/apple.png',
    price: 12000,
    discountPercent: 15,
  ),
  Product(
    id: 2,
    name: 'Pear Uz Garden',
    categoryId: 'fruit',
    image: '$_path/pear.png',
    price: 11000,
  ),
  Product(
    id: 3,
    name: 'Peach Uz Garden',
    categoryId: 'fruit',
    image: '$_path/peach.png',
    price: 11000,
  ),
  Product(
    id: 4,
    name: 'Grape Uz Garden',
    categoryId: 'fruit',
    image: '$_path/grape.png',
    price: 11000,
  ),
  Product(
    id: 5,
    name: 'Watermelon Uz Garden',
    categoryId: 'fruit',
    image: '$_path/watermelon.png',
    price: 11000,
  ),
  Product(
    id: 6,
    name: 'Fanta Water Coca Cola',
    categoryId: 'drinks',
    image: '$_path/fanta.png',
    price: 2000,
  ),
  Product(
    id: 7,
    name: 'Seven Up Coca Cola',
    categoryId: 'drinks',
    image: '$_path/seven_up.png',
    price: 2000,
  ),
  Product(
    id: 8,
    name: 'Nestle Loctel Nestle',
    categoryId: 'drinks',
    image: '$_path/lactel.png',
    price: 2000,
    discountPercent: 10,
  ),
  Product(
    id: 9,
    name: 'Ice cream Imkon',
    categoryId: 'dessert',
    image: '$_path/ice_cream.png',
    price: 2000,
  ),
];
