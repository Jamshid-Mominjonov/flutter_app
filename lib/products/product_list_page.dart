import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'product.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';
import 'products_store.dart';
import 'widgets.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 400) {
      context.read<ProductsStore>().loadMore();
    }
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<ProductsStore>().search(value);
    });
  }

  Future<void> _delete(Product product) async {
    final store = context.read<ProductsStore>();
    if (!await confirmDelete(context, product.title)) return;
    try {
      await store.delete(product);
      if (mounted) showMessage(context, 'DELETE: "${product.title}" o\'chirildi');
    } catch (e) {
      if (mounted) showMessage(context, 'Xatolik: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProductsStore>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('Jami: ${store.total}')),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SearchBar(
              controller: _search,
              hintText: 'Mahsulot qidirish',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: _onSearch,
              trailing: [
                if (_search.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      _onSearch('');
                      setState(() {});
                    },
                  ),
              ],
            ),
          ),
          Expanded(child: _buildBody(store)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openProductForm(context),
        icon: const Icon(Icons.add),
        label: const Text("Qo'shish"),
      ),
    );
  }

  Widget _buildBody(ProductsStore store) {
    if (store.loading && store.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (store.error != null && store.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(store.error!),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: store.refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Qayta urinish'),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: store.refresh,
      child: store.products.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Center(child: Text('Mahsulot topilmadi')),
              ],
            )
          : ListView.builder(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              itemCount: store.products.length + 1,
              itemBuilder: (context, index) {
                if (index == store.products.length) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: store.hasMore
                          ? const CircularProgressIndicator()
                          : Text(
                              'Hammasi yuklandi',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                    ),
                  );
                }
                final product = store.products[index];
                return ProductTile(
                  product: product,
                  isLocal: store.isLocal(product),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  ),
                  onEdit: () => openProductForm(context, product),
                  onDelete: () => _delete(product),
                );
              },
            ),
    );
  }
}

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.isLocal,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final bool isLocal;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = [
      product.category,
      product.brand,
    ].where((s) => s.isNotEmpty).join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: NetImage(url: product.thumbnail),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (details.isNotEmpty)
                      Text(details, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          money(product.price),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        RatingStars(rating: product.rating),
                        if (isLocal) ...[
                          const SizedBox(width: 8),
                          const Chip(
                            label: Text('yangi'),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Tahrirlash (PUT)')),
                  PopupMenuItem(value: 'delete', child: Text("O'chirish (DELETE)")),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
