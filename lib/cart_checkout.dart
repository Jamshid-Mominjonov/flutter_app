import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const CartCheckoutApp());
}

const Color kIndigo = Color(0xFF3B33C7);
const Color kTextDark = Color(0xFF1C1C28);
const Color kTextGrey = Color(0xFF8E8E9A);
const Color kLine = Color(0xFFE6E6EE);
const Color kFieldBg = Color(0xFFF4F4F8);
const Color kPeach = Color(0xFFFDE6DA);
const Color kOrange = Color(0xFFFF6B3D);
const Color kYellow = Color(0xFFFFB81C);

ThemeData cartCheckoutTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kIndigo),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      foregroundColor: kTextDark,
      elevation: 0,
    ),
  );
}

class CartCheckoutApp extends StatelessWidget {
  const CartCheckoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cart & Checkout',
      debugShowCheckedModeBanner: false,
      theme: cartCheckoutTheme(),
      home: const CartScreen(),
    );
  }
}

Route<T> themedRoute<T>(Widget page) {
  return MaterialPageRoute<T>(
    builder: (_) => Theme(data: cartCheckoutTheme(), child: page),
  );
}

class Product {
  const Product(this.name, this.emoji, this.price, this.color);

  final String name;
  final String emoji;
  final double price;
  final Color color;
}

const List<Product> kSampleProducts = [
  Product('Rains Backpack Pacific', '🎒', 71, Color(0xFFE3F7F6)),
  Product('Camber Table Lamp', '🪔', 129, Color(0xFFFDE3D5)),
  Product('Orange Chair', '🪑', 879, Color(0xFFD6F0FB)),
];

class CartItem {
  CartItem(this.product, {this.quantity = 1});

  final Product product;
  int quantity;

  double get total => product.price * quantity;
}

class ShippingAddress {
  const ShippingAddress({
    required this.country,
    required this.city,
    required this.postcode,
    required this.street,
  });

  final String country;
  final String city;
  final String postcode;
  final String street;

  String get oneLine => '$street, $postcode $city, $country';
}

enum PaymentType { paypal, mastercard, visa }

class PaymentInfo {
  const PaymentInfo({
    required this.type,
    required this.holder,
    required this.cardNumber,
    required this.expiry,
  });

  final PaymentType type;
  final String holder;
  final String cardNumber;
  final String expiry;

  String get last4 {
    final digits = cardNumber.replaceAll(' ', '');
    return digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
  }
}

class CartModel extends ChangeNotifier {
  CartModel() {
    refill();
  }

  final List<CartItem> items = [];
  ShippingAddress? address;
  PaymentInfo? payment;

  int get count => items.fold(0, (sum, item) => sum + item.quantity);
  double get total => items.fold(0, (sum, item) => sum + item.total);

  void refill() {
    items
      ..clear()
      ..addAll(kSampleProducts.map(CartItem.new));
    notifyListeners();
  }

  void changeQuantity(CartItem item, int delta) {
    item.quantity = (item.quantity + delta).clamp(1, 99);
    notifyListeners();
  }

  void remove(CartItem item) {
    items.remove(item);
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }
}

final CartModel cart = CartModel();
const String kCartRoute = '/cart';

String money(double value) => '\$${value.toStringAsFixed(0)}';

class BackButtonText extends StatelessWidget {
  const BackButtonText({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => Navigator.maybePop(context),
      style: TextButton.styleFrom(foregroundColor: kTextDark),
      icon: const Icon(Icons.arrow_back_ios_new, size: 16),
      label: const Text('Back'),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: kIndigo,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: subtitle == null
            ? Text(label, style: const TextStyle(fontSize: 15))
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: const TextStyle(fontSize: 12)),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.product, this.size = 52});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: product.color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(product.emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(title, style: const TextStyle(fontSize: 17)),
      content: Text(message, style: const TextStyle(color: kTextGrey)),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(backgroundColor: kIndigo),
          child: Text(confirmText),
        ),
      ],
    ),
  );
  return result ?? false;
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _deleteAll(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Empty Cart',
      message: 'Are you sure you want to delete all items in your cart?',
      confirmText: 'Empty Cart',
    );
    if (ok) cart.clear();
  }

  Future<bool> _deleteItem(BuildContext context, CartItem item) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete "${item.product.name}"',
      message:
          'Are you sure you want to delete "${item.product.name}" from your cart?',
      confirmText: 'Delete',
    );
    if (ok) cart.remove(item);
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final empty = cart.items.isEmpty;
        return Scaffold(
          appBar: AppBar(
            leadingWidth: 90,
            leading: Navigator.of(context).canPop() ? const BackButtonText() : null,
            actions: [
              if (!empty)
                IconButton(
                  tooltip: 'Delete All',
                  onPressed: () => _deleteAll(context),
                  icon: const Icon(Icons.delete_outline),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: empty ? _emptyState(context) : _cartList(context),
        );
      },
    );
  }

  Widget _emptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Spacer(),
          const Icon(Icons.shopping_cart_outlined, size: 56, color: kTextGrey),
          const SizedBox(height: 16),
          const Text(
            'Your cart is empty',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          const Text('Looking for ideas?', style: TextStyle(color: kTextGrey)),
          const Spacer(),
          PrimaryButton(
            label: 'Explore from Products',
            onPressed: cart.refill,
          ),
        ],
      ),
    );
  }

  Widget _cartList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Cart',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
              Text(
                '${cart.count} items',
                style: const TextStyle(color: kTextGrey),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: cart.items.length,
            itemBuilder: (context, index) {
              final item = cart.items[index];
              return Dismissible(
                key: ObjectKey(item),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) => _deleteItem(context, item),
                background: Container(
                  color: const Color(0xFFFFE5E5),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: const Icon(Icons.delete_outline, color: Colors.red),
                ),
                child: _itemRow(context, item),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: PrimaryButton(
            label: 'Check Out',
            subtitle: money(cart.total),
            onPressed: () => Navigator.of(context).push(
              themedRoute(const ShippingAddressScreen()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _itemRow(BuildContext context, CartItem item) {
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
                  item.product.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _stepButton(
                      item.quantity == 1 ? Icons.delete_outline : Icons.remove,
                      () {
                        if (item.quantity == 1) {
                          _deleteItem(context, item);
                        } else {
                          cart.changeQuantity(item, -1);
                        }
                      },
                    ),
                    SizedBox(
                      width: 32,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    _stepButton(Icons.add, () => cart.changeQuantity(item, 1)),
                  ],
                ),
              ],
            ),
          ),
          Text(
            money(item.total),
            style: const TextStyle(color: kTextGrey),
          ),
        ],
      ),
    );
  }

  Widget _stepButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: kFieldBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16, color: kTextDark),
      ),
    );
  }
}

InputDecoration fieldDecoration(String label, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(color: kTextGrey, fontSize: 13),
    enabledBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: kLine),
    ),
    focusedBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: kIndigo, width: 2),
    ),
  );
}

String? requiredField(String? value) =>
    value == null || value.trim().isEmpty ? 'To\'ldiring' : null;

class ShippingAddressScreen extends StatefulWidget {
  const ShippingAddressScreen({super.key, this.editing = false});

  final bool editing;

  @override
  State<ShippingAddressScreen> createState() => _ShippingAddressScreenState();
}

class _ShippingAddressScreenState extends State<ShippingAddressScreen> {
  static const _countries = ['Germany', 'Uzbekistan', 'France', 'USA', 'Turkey'];

  final _formKey = GlobalKey<FormState>();
  late String _country = cart.address?.country ?? 'Germany';
  late final _city = TextEditingController(text: cart.address?.city ?? 'Berlin');
  late final _postcode =
      TextEditingController(text: cart.address?.postcode ?? '10115');
  late final _street =
      TextEditingController(text: cart.address?.street ?? 'Schlesische Str. 25');

  @override
  void dispose() {
    _city.dispose();
    _postcode.dispose();
    _street.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    cart.address = ShippingAddress(
      country: _country,
      city: _city.text.trim(),
      postcode: _postcode.text.trim(),
      street: _street.text.trim(),
    );
    if (widget.editing) {
      Navigator.pop(context);
      return;
    }
    Navigator.of(context).push(themedRoute(const PaymentMethodScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leadingWidth: 90, leading: const BackButtonText()),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Text(
              'Shipping Adress',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _country,
              decoration: fieldDecoration('Country'),
              items: _countries
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) => setState(() => _country = value!),
            ),
            TextFormField(
              controller: _city,
              decoration: fieldDecoration('Town / City'),
              validator: requiredField,
            ),
            TextFormField(
              controller: _postcode,
              decoration: fieldDecoration('Postcode'),
              keyboardType: TextInputType.number,
              validator: requiredField,
            ),
            TextFormField(
              controller: _street,
              decoration: fieldDecoration('Street'),
              validator: requiredField,
            ),
            const SizedBox(height: 12),
            const Text(
              'We will use your address for delivery. You can change it '
              'before placing the order.',
              style: TextStyle(color: kTextGrey, fontSize: 12),
            ),
            const SizedBox(height: 40),
            PrimaryButton(label: 'Next', onPressed: _next),
          ],
        ),
      ),
    );
  }
}

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key, this.editing = false});

  final bool editing;

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  final _formKey = GlobalKey<FormState>();
  PaymentType _type = cart.payment?.type ?? PaymentType.mastercard;
  late final _holder =
      TextEditingController(text: cart.payment?.holder ?? 'Gabriel Chapman');
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  bool _default = true;

  @override
  void dispose() {
    _holder.dispose();
    _number.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  void _next() {
    if (_type != PaymentType.paypal && !_formKey.currentState!.validate()) {
      return;
    }
    cart.payment = PaymentInfo(
      type: _type,
      holder: _holder.text.trim(),
      cardNumber: _type == PaymentType.paypal ? '' : _number.text,
      expiry: _expiry.text,
    );
    if (widget.editing) {
      Navigator.pop(context);
      return;
    }
    Navigator.of(context).push(themedRoute(const CheckoutScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final card = _type != PaymentType.paypal;
    return Scaffold(
      appBar: AppBar(leadingWidth: 90, leading: const BackButtonText()),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Text(
              'Payment Method',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final type in PaymentType.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _type = type),
                      child: PaymentLogo(type: type, selected: type == _type),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _holder,
              decoration: fieldDecoration(card ? 'Name on card' : 'PayPal account'),
              validator: requiredField,
            ),
            if (card) ...[
              TextFormField(
                controller: _number,
                decoration: fieldDecoration('Card number', hint: '0000 0000 0000 0000'),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(16),
                  CardNumberFormatter(),
                ],
                validator: (v) => (v ?? '').replaceAll(' ', '').length == 16
                    ? null
                    : '16 ta raqam kiriting',
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiry,
                      decoration: fieldDecoration('Expiry date', hint: 'MM/YY'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                        ExpiryFormatter(),
                      ],
                      validator: (v) =>
                          RegExp(r'^(0[1-9]|1[0-2])/\d\d$').hasMatch(v ?? '')
                              ? null
                              : 'MM/YY',
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: TextFormField(
                      controller: _cvv,
                      obscureText: true,
                      decoration: fieldDecoration('CVV'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      validator: (v) =>
                          (v ?? '').length == 3 ? null : '3 ta raqam',
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _default,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: kIndigo,
              title: const Text(
                'Set as your default payment method',
                style: TextStyle(fontSize: 13),
              ),
              onChanged: (value) => setState(() => _default = value!),
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Next', onPressed: _next),
          ],
        ),
      ),
    );
  }
}

class PaymentLogo extends StatelessWidget {
  const PaymentLogo({super.key, required this.type, this.selected = false});

  final PaymentType type;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    Widget child;
    switch (type) {
      case PaymentType.paypal:
        child = const Text(
          'P',
          style: TextStyle(
            color: Color(0xFF003087),
            fontSize: 22,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
          ),
        );
      case PaymentType.mastercard:
        child = SizedBox(
          width: 30,
          height: 18,
          child: Stack(
            children: [
              Positioned(left: 0, child: _circle(const Color(0xFFEB001B))),
              Positioned(
                right: 0,
                child: _circle(const Color(0xFFF79E1B).withValues(alpha: 0.9)),
              ),
            ],
          ),
        );
      case PaymentType.visa:
        child = const Text(
          'VISA',
          style: TextStyle(
            color: Color(0xFF1A1F71),
            fontSize: 14,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
          ),
        );
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 64,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFE8E6FB) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? kIndigo : kLine, width: 1.5),
      ),
      child: child,
    );
  }

  Widget _circle(Color color) => Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll('/', '');
    final text = digits.length > 2
        ? '${digits.substring(0, 2)}/${digits.substring(2)}'
        : digits;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _placing = false;

  Future<void> _change(Widget screen) async {
    await Navigator.of(context).push(themedRoute(screen));
    if (mounted) setState(() {});
  }

  Future<void> _placeOrder() async {
    setState(() => _placing = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      themedRoute(const CongratulationsScreen()),
      (route) => route.isFirst || route.settings.name == kCartRoute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final address = cart.address;
    final payment = cart.payment;
    return Scaffold(
      appBar: AppBar(leadingWidth: 90, leading: const BackButtonText()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          const Text(
            'Checkout',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          _section(
            'Shipping Adress',
            onChange: () => _change(const ShippingAddressScreen(editing: true)),
            child: Text(
              address?.oneLine ?? '-',
              style: const TextStyle(color: kTextGrey, fontSize: 13),
            ),
          ),
          const Divider(height: 32, color: kLine),
          _section(
            'Payment',
            onChange: () => _change(const PaymentMethodScreen(editing: true)),
            child: Row(
              children: [
                if (payment != null) PaymentLogo(type: payment.type),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    payment == null
                        ? '-'
                        : payment.type == PaymentType.paypal
                            ? 'PayPal · ${payment.holder}'
                            : '**** **** **** ${payment.last4}\n'
                                '${payment.holder}  ${payment.expiry}',
                    style: const TextStyle(color: kTextGrey, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 32, color: kLine),
          const Text(
            'Review Products',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final item in cart.items)
                Badge(
                  isLabelVisible: item.quantity > 1,
                  backgroundColor: kIndigo,
                  label: Text('${item.quantity}'),
                  child: ProductThumb(product: item.product, size: 64),
                ),
            ],
          ),
          const SizedBox(height: 40),
          PrimaryButton(
            label: _placing ? 'Placing...' : 'Place Order',
            subtitle: money(cart.total),
            onPressed: _placing ? null : _placeOrder,
          ),
        ],
      ),
    );
  }

  Widget _section(
    String title, {
    required VoidCallback onChange,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(
              onPressed: onChange,
              style: TextButton.styleFrom(foregroundColor: kIndigo),
              child: const Text('Change'),
            ),
          ],
        ),
        child,
      ],
    );
  }
}

class CongratulationsScreen extends StatelessWidget {
  const CongratulationsScreen({super.key});

  void _continue(BuildContext context) {
    cart.refill();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _continue(context);
      },
      child: Scaffold(
        backgroundColor: kPeach,
        body: Stack(
          children: [
            Positioned(
              top: -30,
              right: -20,
              child: Container(
                width: 120,
                height: 260,
                decoration: BoxDecoration(
                  color: kOrange,
                  borderRadius: BorderRadius.circular(60),
                ),
              ),
            ),
            Positioned(
              top: 60,
              left: -50,
              child: Container(
                width: 140,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9D3C0),
                  borderRadius: BorderRadius.circular(70),
                ),
              ),
            ),
            Positioned(
              bottom: 120,
              right: -40,
              child: Transform.rotate(
                angle: -0.6,
                child: Container(
                  width: 150,
                  height: 130,
                  decoration: BoxDecoration(
                    color: kYellow,
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              left: -60,
              child: Container(
                width: 220,
                height: 180,
                decoration: BoxDecoration(
                  color: const Color(0xFFFAD9C8),
                  borderRadius: BorderRadius.circular(90),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                child: Column(
                  children: [
                    const Spacer(),
                    const Text(
                      'Congratulations',
                      style: TextStyle(
                        color: kIndigo,
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Your order has been successfully\nplaced.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kIndigo, fontSize: 15),
                    ),
                    const Spacer(),
                    PrimaryButton(
                      label: 'Continue Shopping',
                      onPressed: () => _continue(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
