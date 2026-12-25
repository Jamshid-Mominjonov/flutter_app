import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'product_list_page.dart';
import 'products_api.dart';
import 'products_store.dart';

void main() {
  runApp(const ProductsApp());
}

class ProductsApp extends StatelessWidget {
  const ProductsApp({super.key, this.api});

  final ProductsApi? api;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductsStore(api ?? ProductsApi())..refresh(),
      child: MaterialApp(
        title: 'Products',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
        home: const ProductListPage(),
      ),
    );
  }
}
