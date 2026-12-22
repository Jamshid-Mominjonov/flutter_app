import 'package:flutter/material.dart';

import 'checkout_screens.dart';
import 'state.dart';
import 'widgets.dart';

void backToProductList(BuildContext context) {
  Navigator.of(context).popUntil(
    (route) => route.isFirst || route.settings.name == kProductListRoute,
  );
}

const String kProductListRoute = '/products';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _deleteAll(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l10n.emptyCartTitle,
      message: l10n.emptyCartMessage,
      confirmText: l10n.emptyCartTitle,
    );
    if (ok) shop.clearCart();
  }

  Future<bool> _deleteItem(BuildContext context, CartItem item) async {
    final l10n = context.l10n;
    final name = item.product.name(l10n);
    final ok = await confirmDialog(
      context,
      title: l10n.deleteItemTitle(name),
      message: l10n.deleteItemMessage(name),
      confirmText: l10n.delete,
    );
    if (ok) shop.remove(item);
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: shop,
      builder: (context, _) {
        final l10n = context.l10n;
        final empty = shop.cart.isEmpty;
        return Scaffold(
          appBar: backAppBar(
            context,
            actions: [
              if (!empty)
                IconButton(
                  tooltip: l10n.deleteAll,
                  onPressed: () => _deleteAll(context),
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
          body: empty ? _emptyState(context) : _list(context),
        );
      },
    );
  }

  Widget _emptyState(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Spacer(),
          const Icon(Icons.shopping_cart_outlined, size: 56, color: kTextGrey),
          const SizedBox(height: 16),
          Text(l10n.cartEmpty, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 6),
          Text(l10n.lookingForIdeas, style: const TextStyle(color: kTextGrey)),
          const Spacer(),
          PrimaryButton(
            text: l10n.exploreProducts,
            onPressed: () => backToProductList(context),
          ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.yourCart, style: const TextStyle(fontSize: 24)),
              Text(
                l10n.itemsCount(shop.count),
                style: const TextStyle(color: kTextGrey),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              for (final item in shop.cart)
                Dismissible(
                  key: ObjectKey(item),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => _deleteItem(context, item),
                  background: Container(
                    color: const Color(0xFFFFE5E5),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                  child: _row(context, item),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: PrimaryButton(
            text: l10n.checkOut,
            subtitle: formatPrice(context, shop.total),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShippingAddressScreen()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, CartItem item) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          ProductThumb(product: item.product),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name(l10n),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: item.quantity == 1 ? l10n.delete : l10n.decrease,
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        if (item.quantity == 1) {
                          _deleteItem(context, item);
                        } else {
                          shop.changeQuantity(item, -1);
                        }
                      },
                      icon: Icon(
                        item.quantity == 1 ? Icons.delete_outline : Icons.remove,
                        size: 18,
                      ),
                    ),
                    Text('${item.quantity}'),
                    IconButton(
                      tooltip: l10n.increase,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => shop.changeQuantity(item, 1),
                      icon: const Icon(Icons.add, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            formatPrice(context, item.total),
            style: const TextStyle(color: kTextGrey),
          ),
        ],
      ),
    );
  }
}
