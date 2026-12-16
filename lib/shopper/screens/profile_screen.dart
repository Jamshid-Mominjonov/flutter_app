import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/shop_provider.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: Color(0xFFE8F5E9),
            child: Icon(Icons.person, size: 52, color: kGreen),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Mehmon',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 24),
        _tile(Icons.shopping_cart_outlined, 'Savatdagi mahsulotlar',
            '${shop.cartItemsTotal} ta'),
        _tile(Icons.payments_outlined, 'Savat summasi', formatSum(shop.total)),
        _tile(Icons.favorite_border, 'Yoqtirilganlar',
            '${shop.likedProducts.length} ta'),
      ],
    );
  }

  Widget _tile(IconData icon, String title, String value) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: kGreen),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
