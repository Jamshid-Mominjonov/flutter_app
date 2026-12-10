import 'package:flutter/material.dart';

void main() {
  runApp(const FurnitureApp());
}

const Color kBlue = Color(0xFF2196F3);
const Color kTextDark = Color(0xFF111111);
const Color kCaptionGrey = Color(0xFF8E8E93);
const Color kCardGrey = Color(0xFFF2F2F7);

ThemeData furnitureTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kBlue),
  );
}

class FurnitureApp extends StatelessWidget {
  const FurnitureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Furniture',
      debugShowCheckedModeBanner: false,
      theme: furnitureTheme(),
      home: const FurnitureScreen(),
    );
  }
}

class Product {
  const Product(this.name, this.image, {this.price});

  final String name;
  final String image;
  final double? price;
}

const List<Product> kGallery = [
  Product('Orange Sofa', 'assets/images/sofa.jpg', price: 120),
  Product('Blue Armchair', 'assets/images/office_1.jpg', price: 95),
  Product('Black Chair', 'assets/images/chair_1.jpg', price: 45),
  Product('Gray Office Chair', 'assets/images/office_2.jpg', price: 80),
  Product('Beige Wood Chair', 'assets/images/chair_3.jpg', price: 60),
];

const List<Product> kChairs = [
  Product('Dark color chair', 'assets/images/chair_1.jpg'),
  Product('White leather chair', 'assets/images/chair_2.jpg'),
  Product('Beige wood chair', 'assets/images/chair_3.jpg'),
  Product('Fabric gray chair', 'assets/images/chair_4.jpg'),
  Product('Two chairs and table', 'assets/images/chair_5.jpg'),
];

const List<Product> kOffice = [
  Product('Blue office armchair', 'assets/images/office_1.jpg'),
  Product('Gray office chair', 'assets/images/office_2.jpg'),
  Product('Orange sofa', 'assets/images/sofa.jpg'),
];

class FurnitureScreen extends StatefulWidget {
  const FurnitureScreen({super.key});

  @override
  State<FurnitureScreen> createState() => _FurnitureScreenState();
}

class _FurnitureScreenState extends State<FurnitureScreen> {
  final _pageController = PageController(viewportFraction: 0.94);
  int _page = 0;
  int _cartCount = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _addToCart(Product product) {
    setState(() => _cartCount++);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${product.name} savatga qo\'shildi')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            title: const Text(
              'Furniture',
              style: TextStyle(color: kTextDark),
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: Badge(
                  isLabelVisible: _cartCount > 0,
                  label: Text('$_cartCount'),
                  child: const Icon(Icons.shopping_cart_outlined, color: kBlue),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverToBoxAdapter(child: _gallery()),
          SliverToBoxAdapter(child: _dots()),
          _sectionHeader('Styled Chairs', showViewAll: true),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _chairTile(kChairs[index]),
                childCount: kChairs.length,
              ),
            ),
          ),
          _sectionHeader('Office Furniture'),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(
                      kOffice[index].image,
                      height: 110,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                childCount: kOffice.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gallery() {
    return SizedBox(
      height: 240,
      child: PageView.builder(
        controller: _pageController,
        padEnds: false,
        itemCount: kGallery.length,
        onPageChanged: (page) => setState(() => _page = page),
        itemBuilder: (context, index) {
          final product = kGallery[index];
          return Padding(
            padding: EdgeInsets.only(left: index == 0 ? 16 : 4, right: 4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Column(
                children: [
                  Expanded(
                    child: Image.asset(
                      product.image,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    color: kCardGrey,
                    padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  color: kTextDark,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '\$${product.price!.toStringAsFixed(1)}',
                                style: const TextStyle(
                                  color: kBlue,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _addToCart(product),
                          icon: const Icon(
                            Icons.add_shopping_cart,
                            color: kBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dots() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < kGallery.length; i++)
            GestureDetector(
              onTap: () => _pageController.animateToPage(
                i,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _page ? kTextDark : const Color(0xFFB0B0B5),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, {bool showViewAll = false}) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: kTextDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (showViewAll)
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AllChairsScreen()),
                ),
                style: TextButton.styleFrom(foregroundColor: kBlue),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('View All', style: TextStyle(fontSize: 15)),
                    Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chairTile(Product product) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        color: kCardGrey,
        child: Column(
          children: [
            Expanded(
              child: Image.asset(
                product.image,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(
              height: 38,
              child: Center(
                child: Text(
                  product.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(color: kCaptionGrey, fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AllChairsScreen extends StatelessWidget {
  const AllChairsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(
            pinned: true,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            title: Text('Styled Chairs'),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final chair = kChairs[index];
                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.asset(
                      chair.image,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(chair.name),
                );
              },
              childCount: kChairs.length,
            ),
          ),
        ],
      ),
    );
  }
}
