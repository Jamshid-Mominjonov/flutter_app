import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

const Color kNavy = Color(0xFF1E1650);
const Color kPurple = Color(0xFF8B55D9);
const Color kMint = Color(0xFF9DF5DC);
const Color kLavender = Color(0xFFC3C8F7);
const Color kGrey = Color(0xFFEEF0F7);
const Color kIconGrey = Color(0xFF9A9CAE);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shoes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: kPurple),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          foregroundColor: kNavy,
          elevation: 0,
        ),
      ),
      home: const ShoesScreen(),
    );
  }
}

class Shoe {
  const Shoe(this.name, this.brand, this.price);

  final String name;
  final String brand;
  final double price;
}

const List<Shoe> kShoes = [
  Shoe('Air Max 90', 'Nike', 120),
  Shoe('Ultraboost 22', 'Adidas', 180),
  Shoe('Classic Leather', 'Reebok', 75),
  Shoe('Chuck Taylor', 'Converse', 60),
  Shoe('Old Skool', 'Vans', 70),
];

class Customer {
  const Customer({
    required this.name,
    required this.surname,
    required this.email,
    required this.phone,
    required this.address,
  });

  final String name;
  final String surname;
  final String email;
  final String phone;
  final String address;
}

class CartModel extends ChangeNotifier {
  final Map<Shoe, int> items = {};

  int get count => items.values.fold(0, (a, b) => a + b);

  double get total =>
      items.entries.fold(0, (sum, e) => sum + e.key.price * e.value);

  void add(Shoe shoe) {
    items[shoe] = (items[shoe] ?? 0) + 1;
    notifyListeners();
  }

  void remove(Shoe shoe) {
    final quantity = items[shoe] ?? 0;
    if (quantity <= 1) {
      items.remove(shoe);
    } else {
      items[shoe] = quantity - 1;
    }
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }
}

final CartModel cart = CartModel();

String money(double value) => '\$${value.toStringAsFixed(2)}';

const TextStyle kTitleStyle = TextStyle(
  color: kNavy,
  fontSize: 26,
  fontWeight: FontWeight.bold,
);

Future<bool?> askYesNo(BuildContext context, String question) {
  return showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: 0.785,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: kMint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Transform.rotate(
                  angle: -0.785,
                  child: const Icon(Icons.help_outline, color: kNavy, size: 34),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              question,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: kNavy,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kNavy,
                      side: const BorderSide(color: kNavy),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('NO'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: kPurple,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('YES'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class MainButton extends StatelessWidget {
  const MainButton({super.key, required this.text, required this.onPressed});

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: kLavender,
          foregroundColor: kNavy,
          disabledBackgroundColor: kGrey,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: kGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.image_outlined, color: kIconGrey, size: size * 0.6),
    );
  }
}

class ItemRow extends StatelessWidget {
  const ItemRow({
    super.key,
    required this.shoe,
    this.subtitle,
    this.trailing,
  });

  final Shoe shoe;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const ImagePlaceholder(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shoe.name,
                  style: const TextStyle(
                    color: kNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle ?? '${shoe.brand} · ${money(shoe.price)}',
                  style: const TextStyle(color: kIconGrey, fontSize: 13),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class SquareIconButton extends StatelessWidget {
  const SquareIconButton({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kLavender,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, color: kNavy, size: 20),
        ),
      ),
    );
  }
}

class ShoesScreen extends StatelessWidget {
  const ShoesScreen({super.key});

  Future<void> _addToCart(BuildContext context, Shoe shoe) async {
    cart.add(shoe);
    final more = await askYesNo(context, 'Add more items?');
    if (more == false && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CartScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shoes', style: kTitleStyle),
        centerTitle: false,
        actions: [
          ListenableBuilder(
            listenable: cart,
            builder: (context, _) => IconButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CartScreen()),
              ),
              icon: Badge(
                isLabelVisible: cart.count > 0,
                backgroundColor: kPurple,
                label: Text('${cart.count}'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        itemCount: kShoes.length,
        itemBuilder: (context, index) {
          final shoe = kShoes[index];
          return ItemRow(
            shoe: shoe,
            trailing: SquareIconButton(
              icon: Icons.add,
              onTap: () => _addToCart(context, shoe),
            ),
          );
        },
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context) async {
    final hasAccount = await askYesNo(context, 'Do you have an account?');
    if (hasAccount == null || !context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => hasAccount
            ? const FinishOrderScreen(customer: null)
            : const RegisterScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart', style: kTitleStyle),
        centerTitle: false,
      ),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          if (cart.items.isEmpty) {
            return const Center(
              child: Text(
                'Savat bo\'sh',
                style: TextStyle(color: kIconGrey, fontSize: 16),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: cart.items.entries
                        .map(
                          (e) => ItemRow(
                            shoe: e.key,
                            subtitle: '${e.value} × ${money(e.key.price)}',
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SquareIconButton(
                                  icon: Icons.remove,
                                  onTap: () => cart.remove(e.key),
                                ),
                                const SizedBox(width: 8),
                                SquareIconButton(
                                  icon: Icons.add,
                                  onTap: () => cart.add(e.key),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const Divider(color: kGrey, thickness: 2),
                TotalRow(total: cart.total),
                const SizedBox(height: 24),
                MainButton(
                  text: 'Check out',
                  onPressed: () => _checkout(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class TotalRow extends StatelessWidget {
  const TotalRow({super.key, required this.total});

  final double total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Text(
            'Total',
            style: TextStyle(color: kIconGrey, fontSize: 16),
          ),
          const Spacer(),
          Text(
            money(total),
            style: const TextStyle(
              color: kNavy,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _surname = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _surname, _email, _phone, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final customer = Customer(
      name: _name.text.trim(),
      surname: _surname.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => FinishOrderScreen(customer: customer),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register', style: kTitleStyle),
        centerTitle: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _field(_name, 'Name'),
            _field(_surname, 'Surname'),
            _field(
              _email,
              'Email',
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
                      ? null
                      : 'To\'g\'ri email kiriting',
            ),
            _field(_phone, 'Phone', keyboardType: TextInputType.phone),
            _field(_address, 'Address'),
            const SizedBox(height: 24),
            MainButton(text: 'Register', onPressed: _submit),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator ??
            (v) => v == null || v.trim().isEmpty ? '$hint kiriting' : null,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: kIconGrey),
          filled: true,
          fillColor: kGrey,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class FinishOrderScreen extends StatelessWidget {
  const FinishOrderScreen({super.key, required this.customer});

  final Customer? customer;

  @override
  Widget build(BuildContext context) {
    final entries = cart.items.entries.toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Finish order', style: kTitleStyle),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView(
                children: [
                  ...entries.map(
                    (e) => ItemRow(
                      shoe: e.key,
                      subtitle: '${e.value} × ${money(e.key.price)}',
                    ),
                  ),
                  const Divider(color: kGrey, thickness: 2),
                  TotalRow(total: cart.total),
                  const SizedBox(height: 8),
                  if (customer != null) ...[
                    _info('${customer!.name} ${customer!.surname}'),
                    _info(customer!.email),
                    _info(customer!.phone),
                    _info(customer!.address),
                  ] else
                    _info('Hisobingizdagi ma\'lumotlar bo\'yicha yetkaziladi'),
                ],
              ),
            ),
            MainButton(
              text: 'Confirm order',
              onPressed: entries.isEmpty
                  ? null
                  : () {
                      cart.clear();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const SuccessScreen()),
                        (route) => false,
                      );
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(color: kIconGrey, fontSize: 15)),
    );
  }
}

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(color: kPurple, width: 4),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.check, color: kNavy, size: 64),
              ),
              const SizedBox(height: 32),
              const Text(
                'Buyurtma qabul qilindi!',
                style: TextStyle(
                  color: kNavy,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              MainButton(
                text: 'Back to shop',
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const ShoesScreen()),
                  (route) => false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
