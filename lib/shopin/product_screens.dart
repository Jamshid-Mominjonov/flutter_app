import 'package:flutter/material.dart';

import 'cart_screens.dart';
import 'state.dart';
import 'widgets.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  ProductCategory? _category;
  bool _grid = true;
  bool _searching = false;
  String _query = '';

  List<Product> _filtered(BuildContext context) {
    final l10n = context.l10n;
    final query = _query.toLowerCase();
    return kProducts.where((p) {
      final inTab = _category == null ? p.isNew : p.category == _category;
      return inTab && p.name(l10n).toLowerCase().contains(query);
    }).toList();
  }

  void _open(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final products = _filtered(context);
    final tabs = <(ProductCategory?, String)>[
      (null, l10n.categoryNew),
      for (final c in ProductCategory.values) (c, c.label(l10n)),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: _searching
            ? TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  border: InputBorder.none,
                ),
              )
            : Text(l10n.productListTitle),
        actions: [
          IconButton(
            tooltip: l10n.searchHint,
            onPressed: () => setState(() {
              _searching = !_searching;
              _query = '';
            }),
            icon: Icon(_searching ? Icons.close : Icons.search),
          ),
          const CartButton(),
          const LanguageButton(),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final tab in tabs)
                  GestureDetector(
                    onTap: () => setState(() => _category = tab.$1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: tab.$1 == _category
                                ? kTextDark
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        tab.$2,
                        style: TextStyle(
                          color: tab.$1 == _category ? kTextDark : kTextGrey,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () => setState(() => _grid = !_grid),
              icon: Icon(
                _grid ? Icons.grid_view_rounded : Icons.view_list_rounded,
                size: 20,
                color: kTextGrey,
              ),
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? Center(
                    child: Text(
                      l10n.nothingFound,
                      style: const TextStyle(color: kTextGrey),
                    ),
                  )
                : _grid
                    ? GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.7,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, i) => _gridCard(products[i]),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: products.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, i) => _listTile(products[i]),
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
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: product.color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(product.emoji, style: const TextStyle(fontSize: 64)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatPrice(context, product.price),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _listTile(Product product) {
    final l10n = context.l10n;
    return ListTile(
      onTap: () => _open(product),
      contentPadding: EdgeInsets.zero,
      leading: ProductThumb(product: product, size: 64),
      title: Text(product.name(l10n)),
      subtitle: Text(product.categoryName(l10n)),
      trailing: Text(formatPrice(context, product.price)),
    );
  }
}

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = product.name(l10n);
    return Scaffold(
      appBar: backAppBar(context, actions: const [CartButton()]),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(name, style: const TextStyle(fontSize: 22)),
          ),
          Expanded(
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
                      color: Colors.white,
                      child: Text(formatPrice(context, product.price)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              children: [
                Text(
                  product.categoryName(l10n),
                  style: const TextStyle(color: kTextGrey, fontSize: 13),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stars(rating: product.rating, size: 20),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReviewsScreen(product: product),
                        ),
                      ),
                      child: Text(l10n.reviewsCount(product.reviewCount)),
                    ),
                  ],
                ),
                PrimaryButton(
                  text: l10n.addToCart,
                  onPressed: () {
                    shop.add(product);
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                ),
              ],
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
    final l10n = context.l10n;
    return Scaffold(
      appBar: backAppBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            l10n.reviewsTitle(product.reviewCount),
            style: const TextStyle(fontSize: 22),
          ),
          const SizedBox(height: 12),
          for (final review in kReviews) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFFDEBC2),
                child: Text(review.avatar),
              ),
              title: Text(
                review.author,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Row(
                children: [
                  Stars(rating: review.rating, size: 13),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.reviewedOn(review.date),
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              review.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(review.text, style: const TextStyle(color: kTextGrey)),
            const Divider(height: 28),
          ],
        ],
      ),
    );
  }
}
