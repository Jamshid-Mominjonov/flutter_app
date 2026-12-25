import 'package:flutter/foundation.dart';

import 'product.dart';
import 'products_api.dart';

class ProductsStore extends ChangeNotifier {
  ProductsStore(this.api);

  static const pageSize = 20;

  final ProductsApi api;
  final Set<int> _localIds = {};
  int _deleted = 0;

  List<Product> products = [];
  int total = 0;
  String query = '';
  bool loading = false;
  bool loadingMore = false;
  String? error;

  int get _serverOffset => products.length - _localIds.length + _deleted;

  bool get hasMore => _serverOffset < total;

  bool isLocal(Product product) => _localIds.contains(product.id);

  Future<void> refresh() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final page = await api.getProducts(limit: pageSize, query: query);
      products = page.products;
      total = page.total;
      _localIds.clear();
      _deleted = 0;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (loading || loadingMore || !hasMore) return;
    loadingMore = true;
    notifyListeners();
    try {
      final page = await api.getProducts(
        limit: pageSize,
        skip: _serverOffset,
        query: query,
      );
      final ids = products.map((p) => p.id).toSet();
      products = [
        ...products,
        ...page.products.where((p) => !ids.contains(p.id)),
      ];
      total = page.total;
    } catch (e) {
      error = e.toString();
    } finally {
      loadingMore = false;
      notifyListeners();
    }
  }

  Future<void> search(String value) {
    query = value;
    return refresh();
  }

  Future<Product> add(ProductInput input) async {
    final created = await api.addProduct(input);
    final ids = products.map((p) => p.id).toSet();
    var id = created.id;
    while (ids.contains(id)) {
      id++;
    }
    final product = created.merge(input, id: id);
    _localIds.add(product.id);
    products = [product, ...products];
    notifyListeners();
    return product;
  }

  Future<Product> update(Product product, ProductInput input) async {
    Product updated;
    if (isLocal(product)) {
      updated = product.merge(input);
    } else {
      final response = await api.updateProduct(product.id, input);
      updated = product.merge(
        ProductInput.fromProduct(response),
        id: product.id,
      );
    }
    products = [for (final p in products) p.id == product.id ? updated : p];
    notifyListeners();
    return updated;
  }

  Future<void> delete(Product product) async {
    if (!isLocal(product)) {
      final deleted = await api.deleteProduct(product.id);
      if (!deleted) {
        throw const ProductsApiException("Server o'chirishni tasdiqlamadi");
      }
      _deleted++;
    }
    _localIds.remove(product.id);
    products = products.where((p) => p.id != product.id).toList();
    notifyListeners();
  }
}
