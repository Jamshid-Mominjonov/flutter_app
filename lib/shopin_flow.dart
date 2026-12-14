import 'package:flutter/material.dart';

void main() {
  runApp(const ShopinApp());
}

const Color kIndigo = Color(0xFF3B33C7);
const Color kNavy = Color(0xFF2B2A8C);
const Color kOrange = Color(0xFFFF6B3D);
const Color kYellow = Color(0xFFFFB81C);
const Color kPeach = Color(0xFFFDE6DA);
const Color kTextDark = Color(0xFF1C1C28);
const Color kTextGrey = Color(0xFF8E8E9A);
const Color kStar = Color(0xFFFFB81C);

ThemeData shopinTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kIndigo),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      foregroundColor: kTextDark,
      elevation: 0,
    ),
  );
}

class ShopinApp extends StatelessWidget {
  const ShopinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopin',
      debugShowCheckedModeBanner: false,
      theme: shopinTheme(),
      home: const WelcomeScreen(),
    );
  }
}

class Product {
  const Product({
    required this.name,
    required this.category,
    required this.emoji,
    required this.price,
    required this.color,
    required this.rating,
    required this.reviewCount,
  });

  final String name;
  final String category;
  final String emoji;
  final double price;
  final Color color;
  final int rating;
  final int reviewCount;
}

class Review {
  const Review(this.name, this.avatar, this.rating, this.date, this.title, this.text);

  final String name;
  final String avatar;
  final int rating;
  final String date;
  final String title;
  final String text;
}

const List<String> kCategories = ['New', 'Furniture', 'Electronic', 'Fashion'];

const List<Product> kProducts = [
  Product(
    name: 'Orange Chair',
    category: 'Furniture',
    emoji: '🪑',
    price: 879,
    color: Color(0xFFD6F0FB),
    rating: 4,
    reviewCount: 45,
  ),
  Product(
    name: 'City Bicycle',
    category: 'New',
    emoji: '🚲',
    price: 2600,
    color: Color(0xFFFDE3D5),
    rating: 5,
    reviewCount: 18,
  ),
  Product(
    name: 'Smart Speaker',
    category: 'Electronic',
    emoji: '🔊',
    price: 149,
    color: Color(0xFFFDEBC2),
    rating: 4,
    reviewCount: 32,
  ),
  Product(
    name: 'Blue Backpack',
    category: 'Fashion',
    emoji: '🎒',
    price: 89,
    color: Color(0xFFE3F7F6),
    rating: 5,
    reviewCount: 27,
  ),
  Product(
    name: 'Floor Lamp',
    category: 'Furniture',
    emoji: '🪔',
    price: 129,
    color: Color(0xFFEDE7FB),
    rating: 3,
    reviewCount: 9,
  ),
  Product(
    name: 'Headphones',
    category: 'Electronic',
    emoji: '🎧',
    price: 199,
    color: Color(0xFFE6F4EA),
    rating: 5,
    reviewCount: 61,
  ),
];

const List<Review> kReviews = [
  Review('Jessie Phelps', '👩🏼', 5, 'Jan 10, 2024', 'Great chair',
      'Recommend to friends and family, so comfortable. Sturdy and durable. Very happy with this purchase!'),
  Review('Larry May', '👨🏻', 5, 'Dec 14, 2023', 'Love new chairs',
      'Very happy with my new chair. This is a great addition to my office.'),
  Review('Bradley Parks', '🧔🏽', 4, 'Dec 3, 2023', 'Place to relax in bedroom',
      'Well worth the long wait for delivery. Very sturdy and comfortable at the end of the day.'),
  Review('Jackson Rogers', '👨🏾', 4, 'Nov 12, 2023', 'A bit of a wait, but worth it',
      'Went great with our decor. Perfect comfort and easy to clean.'),
  Review('Mia Collins', '👩🏻', 5, 'Oct 28, 2023', 'Perfect color',
      'The orange color is exactly as in the photos. Five stars.'),
];

String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

class CartModel extends ChangeNotifier {
  final List<Product> items = [];

  void add(Product product) {
    items.add(product);
    notifyListeners();
  }
}

final CartModel cart = CartModel();
bool isUserSignedIn = false;
const String kProductsRoute = '/products';

class Stars extends StatelessWidget {
  const Stars({super.key, required this.rating, this.size = 14});

  final int rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(
            i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
            color: kStar,
            size: size,
          ),
      ],
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _explore(BuildContext context) {
    final next = isUserSignedIn ? const ProductListScreen() : const SignInScreen();
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(name: isUserSignedIn ? kProductsRoute : null),
        builder: (_) => Theme(data: shopinTheme(), child: next),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPeach,
      body: Stack(
        children: [
          Positioned(
            top: -40,
            right: -30,
            child: _blob(kOrange, 200, 140, const BorderRadius.only(
              bottomLeft: Radius.circular(80),
              bottomRight: Radius.circular(20),
              topLeft: Radius.circular(40),
            )),
          ),
          Positioned(
            top: 120,
            left: -60,
            child: _blob(const Color(0xFFFAD6C4), 180, 220, BorderRadius.circular(100)),
          ),
          Positioned(
            bottom: 120,
            right: -40,
            child: _blob(const Color(0xFFF8D2BF), 160, 260, BorderRadius.circular(90)),
          ),
          Positioned(
            bottom: 70,
            left: -30,
            child: Transform.rotate(
              angle: -0.5,
              child: _blob(kYellow, 170, 150, const BorderRadius.only(
                topLeft: Radius.circular(70),
                topRight: Radius.circular(30),
                bottomRight: Radius.circular(90),
              )),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const Text(
                    'SHOPIN',
                    style: TextStyle(
                      color: kNavy,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 12,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Amazing shopping',
                    style: TextStyle(color: kNavy, fontSize: 22),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Experience a new way\nof shopping',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kNavy, fontSize: 14, height: 1.5),
                  ),
                  const Spacer(flex: 4),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () => _explore(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: kIndigo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text('Explore', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(Color color, double width, double height, BorderRadius radius) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: color, borderRadius: radius),
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();

  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    isUserSignedIn = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        settings: const RouteSettings(name: kProductsRoute),
        builder: (_) => Theme(
          data: shopinTheme(),
          child: const ProductListScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Is user signed in? — Yo\'q. Avval tizimga kiring.',
              style: TextStyle(color: kTextGrey),
            ),
            const SizedBox(height: 24),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v != null && v.contains('@') ? null : 'Email kiriting',
            ),
            const SizedBox(height: 16),
            TextFormField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v != null && v.length >= 6 ? null : 'Kamida 6 ta belgi',
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _signIn,
              style: FilledButton.styleFrom(
                backgroundColor: kIndigo,
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Sign in'),
            ),
          ],
        ),
      ),
    );
  }
}

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => IconButton(
        onPressed: () => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Savatda ${cart.items.length} ta mahsulot')),
          ),
        icon: Badge(
          isLabelVisible: cart.items.isNotEmpty,
          backgroundColor: kIndigo,
          label: Text('${cart.items.length}'),
          child: const Icon(Icons.shopping_cart_outlined),
        ),
      ),
    );
  }
}

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  int _tab = 0;
  bool _grid = true;
  bool _searching = false;
  String _query = '';

  List<Product> get _filtered {
    final category = kCategories[_tab];
    return kProducts.where((p) {
      final inCategory = category == 'New' || p.category == category;
      final matches = p.name.toLowerCase().contains(_query.toLowerCase());
      return inCategory && matches;
    }).toList();
  }

  void _open(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Theme(
          data: shopinTheme(),
          child: ProductDetailsScreen(product: product),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = _filtered;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: _searching
            ? TextField(
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search products',
                  border: InputBorder.none,
                ),
              )
            : const Text(
                'Product List',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
              ),
        actions: [
          IconButton(
            onPressed: () => setState(() {
              _searching = !_searching;
              _query = '';
            }),
            icon: Icon(_searching ? Icons.close : Icons.search),
          ),
          const CartButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: kCategories.length,
              itemBuilder: (context, index) {
                final selected = index == _tab;
                return GestureDetector(
                  onTap: () => setState(() => _tab = index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: selected ? kTextDark : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(
                      kCategories[index],
                      style: TextStyle(
                        color: selected ? kTextDark : kTextGrey,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () => setState(() => _grid = !_grid),
              icon: Icon(
                _grid ? Icons.grid_view_rounded : Icons.view_list_rounded,
                color: kTextGrey,
                size: 20,
              ),
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? const Center(
                    child: Text('Hech narsa topilmadi',
                        style: TextStyle(color: kTextGrey)),
                  )
                : _grid
                    ? GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.68,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) =>
                            _gridCard(products[index]),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: products.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _listTile(products[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _gridCard(Product product) {
    return GestureDetector(
      onTap: () => _open(product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Hero(
              tag: product.name,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: product.color,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(product.emoji, style: const TextStyle(fontSize: 64)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatPrice(product.price),
                  style: const TextStyle(
                    color: kTextDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.more_horiz, color: kTextGrey, size: 18),
            ],
          ),
        ],
      ),
    );
  }

  Widget _listTile(Product product) {
    return InkWell(
      onTap: () => _open(product),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Hero(
            tag: product.name,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: product.color,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(product.emoji, style: const TextStyle(fontSize: 40)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(product.category,
                    style: const TextStyle(color: kTextGrey, fontSize: 12)),
                const SizedBox(height: 4),
                Stars(rating: product.rating),
              ],
            ),
          ),
          Text(
            formatPrice(product.price),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  void _addToCart(BuildContext context) {
    cart.add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${product.name} savatga qo\'shildi')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 90,
        leading: TextButton.icon(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(foregroundColor: kTextDark),
          icon: const Icon(Icons.arrow_back_ios_new, size: 16),
          label: const Text('Back'),
        ),
        actions: const [CartButton(), SizedBox(width: 8)],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(
              product.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Hero(
              tag: product.name,
              child: Container(
                width: double.infinity,
                color: product.color,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(product.emoji, style: const TextStyle(fontSize: 140)),
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '\$${product.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: kTextDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Column(
              children: [
                Text(product.category,
                    style: const TextStyle(color: kTextGrey, fontSize: 13)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stars(rating: product.rating, size: 20),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => Theme(
                            data: shopinTheme(),
                            child: ReviewsScreen(product: product),
                          ),
                        ),
                      ),
                      child: Text(
                        '${product.reviewCount} reviews',
                        style: const TextStyle(
                          color: kIndigo,
                          decoration: TextDecoration.underline,
                          decorationColor: kIndigo,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => _addToCart(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: kIndigo,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text('Add to Cart'),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context)
                        .popUntil((r) => r.settings.name == kProductsRoute || r.isFirst),
                    icon: const Icon(Icons.home_outlined, color: kTextGrey),
                  ),
                  const CartButton(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.favorite_border, color: kTextGrey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewsScreen extends StatelessWidget {
  const ReviewsScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 90,
        leading: TextButton.icon(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(foregroundColor: kTextDark),
          icon: const Icon(Icons.arrow_back_ios_new, size: 16),
          label: const Text('Back'),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount: kReviews.length + 1,
        separatorBuilder: (context, index) =>
            index == 0 ? const SizedBox(height: 12) : const Divider(height: 28),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Text(
              'Reviews(${product.reviewCount})',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
            );
          }
          final review = kReviews[index - 1];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFFFDEBC2),
                    child: Text(review.avatar, style: const TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: [
                          Stars(rating: review.rating, size: 13),
                          const SizedBox(width: 8),
                          Text(
                            'Reviewed on ${review.date}',
                            style: const TextStyle(color: kTextGrey, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(review.title,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                review.text,
                style: const TextStyle(color: kTextGrey, fontSize: 13, height: 1.4),
              ),
            ],
          );
        },
      ),
    );
  }
}
