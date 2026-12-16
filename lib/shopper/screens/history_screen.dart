import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/shop_provider.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final liked = context.watch<ShopProvider>().likedProducts;
    if (liked.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite_border, size: 64, color: kTextGrey),
              SizedBox(height: 12),
              Text(
                'Hali yoqtirilgan mahsulot yo\'q.\n'
                'Mahsulotdagi ♡ belgisini bosing.',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextGrey, fontSize: 15),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
          child: Row(
            children: [
              Text(
                'Yoqtirilganlar (${liked.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.read<ShopProvider>().clearLikes(),
                child: const Text('Tozalash'),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.6,
            ),
            itemCount: liked.length,
            itemBuilder: (context, index) => ProductCard(product: liked[index]),
          ),
        ),
      ],
    );
  }
}
