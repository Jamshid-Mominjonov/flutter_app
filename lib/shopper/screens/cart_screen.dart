import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/shop_provider.dart';
import '../widgets/common.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: kRed),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _clearAll(BuildContext context) async {
    final shop = context.read<ShopProvider>();
    if (shop.cartCount == 0) return;
    final ok = await _confirm(
      context,
      title: 'Savatni tozalash',
      message: 'Savatdagi barcha mahsulotlar o\'chirilsinmi?',
      action: 'O\'chirish',
    );
    if (ok) shop.clearCart();
  }

  Future<void> _removeLine(BuildContext context, Product product) async {
    final shop = context.read<ShopProvider>();
    final ok = await _confirm(
      context,
      title: product.name,
      message: 'Bu mahsulot savatdan olib tashlansinmi?',
      action: 'Olib tashlash',
    );
    if (!ok || !context.mounted) return;
    final quantity = shop.quantityOf(product);
    shop.removeFromCart(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} olib tashlandi'),
          action: SnackBarAction(
            label: 'Qaytarish',
            onPressed: () {
              for (var i = 0; i < quantity; i++) {
                shop.addToCart(product);
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final lines = shop.cartLines;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Shopping Cart'),
        actions: [
          IconButton(
            tooltip: 'Delete',
            onPressed: lines.isEmpty ? null : () => _clearAll(context),
            icon: const Icon(Icons.delete_outline),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: lines.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: kTextGrey),
                  SizedBox(height: 12),
                  Text('Savat bo\'sh', style: TextStyle(color: kTextGrey, fontSize: 16)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final line in lines)
                  Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.black26),
                            ),
                            child: Image.asset(line.product.image),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line.product.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  formatSum(line.product.finalPrice),
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    _stepButton(
                                      Icons.remove,
                                      () => shop.decrement(line.product),
                                    ),
                                    SizedBox(
                                      width: 32,
                                      child: Text(
                                        '${line.quantity}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ),
                                    _stepButton(
                                      Icons.add,
                                      () => shop.increment(line.product),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Cancel',
                            onPressed: () => _removeLine(context, line.product),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                  ),
                Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatSum(shop.total),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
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

  Widget _stepButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFFEEEEEE),
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: SizedBox(width: 26, height: 26, child: Icon(icon, size: 18)),
      ),
    );
  }
}
