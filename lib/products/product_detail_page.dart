import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'product.dart';
import 'product_form_page.dart';
import 'products_store.dart';
import 'widgets.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late Future<Product> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Product> _load() {
    final store = context.read<ProductsStore>();
    if (store.isLocal(widget.product)) return Future.value(widget.product);
    return store.api.getProduct(widget.product.id);
  }

  Product _current(ProductsStore store, Product fetched) {
    return store.products.firstWhere(
      (p) => p.id == fetched.id,
      orElse: () => fetched,
    );
  }

  Future<void> _delete(Product product) async {
    final store = context.read<ProductsStore>();
    if (!await confirmDelete(context, product.title)) return;
    try {
      await store.delete(product);
      if (!mounted) return;
      showMessage(context, 'DELETE: "${product.title}" o\'chirildi');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showMessage(context, 'Xatolik: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProductsStore>();
    return FutureBuilder<Product>(
      future: _future,
      builder: (context, snapshot) {
        final fetched = snapshot.data;
        final product = fetched == null ? null : _current(store, fetched);
        return Scaffold(
          appBar: AppBar(
            title: Text(product?.title ?? widget.product.title),
            actions: [
              if (product != null) ...[
                IconButton(
                  tooltip: 'Tahrirlash (PUT)',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final updated = await openProductForm(context, product);
                    if (updated != null && mounted) {
                      setState(() => _future = Future.value(updated));
                    }
                  },
                ),
                IconButton(
                  tooltip: "O'chirish (DELETE)",
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(product),
                ),
              ],
            ],
          ),
          body: snapshot.hasError
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${snapshot.error}'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => setState(() => _future = _load()),
                        child: const Text('Qayta urinish'),
                      ),
                    ],
                  ),
                )
              : product == null
              ? const Center(child: CircularProgressIndicator())
              : _Details(product: product),
        );
      },
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final images = product.images.isNotEmpty
        ? product.images
        : [product.thumbnail];
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        SizedBox(
          height: 280,
          child: PageView(
            children: [
              for (final url in images)
                NetImage(url: url, fit: BoxFit.contain),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    money(product.price),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (product.discountPercentage > 0)
                    Chip(
                      label: Text(
                        '-${product.discountPercentage.toStringAsFixed(0)}%',
                      ),
                    ),
                  const Spacer(),
                  RatingStars(rating: product.rating),
                ],
              ),
              const SizedBox(height: 12),
              _InfoRow(label: 'ID', value: '${product.id}'),
              _InfoRow(label: 'Kategoriya', value: product.category),
              _InfoRow(label: 'Brend', value: product.brand),
              _InfoRow(label: 'Omborda', value: '${product.stock} ta'),
              const SizedBox(height: 12),
              Text(product.description, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
