import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/shop_provider.dart';
import '../screens/cart_screen.dart';

const Color kGreen = Color(0xFF43A047);
const Color kRed = Color(0xFFE53935);
const Color kTextDark = Color(0xFF1C1C1C);
const Color kTextGrey = Color(0xFF757575);

String formatSum(num value) {
  final rounded = value.round();
  return '$rounded sum';
}

class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<ShopProvider, int>((shop) => shop.cartCount);
    return IconButton(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CartScreen()),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        backgroundColor: kRed,
        child: const Icon(Icons.shopping_cart, color: kTextDark),
      ),
    );
  }
}

class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    required this.finalPrice,
    this.hasDiscount = false,
  });

  final int price;
  final double finalPrice;
  final bool hasDiscount;

  @override
  Widget build(BuildContext context) {
    if (!hasDiscount) {
      return Text(
        formatSum(price),
        style: const TextStyle(fontSize: 13, color: kTextDark),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatSum(price),
          style: const TextStyle(
            fontSize: 11,
            color: kTextDark,
            decoration: TextDecoration.lineThrough,
          ),
        ),
        Text(
          formatSum(finalPrice),
          style: const TextStyle(fontSize: 13, color: kRed),
        ),
      ],
    );
  }
}
