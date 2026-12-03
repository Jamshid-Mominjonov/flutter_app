import 'package:flutter/material.dart';

void main() {
  runApp(const PaymentMethodApp());
}

const Color kBlue = Color(0xFF1F3FF5);
const Color kSelectedBg = Color(0xFFE8EFFD);
const Color kTextDark = Color(0xFF1F2430);
const Color kTextGrey = Color(0xFF6B7280);

ThemeData paymentTheme() {
  return ThemeData(
    scaffoldBackgroundColor: const Color(0xFF3A3D45),
    colorScheme: ColorScheme.fromSeed(seedColor: kBlue),
  );
}

class PaymentMethodApp extends StatelessWidget {
  const PaymentMethodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Payment method',
      debugShowCheckedModeBanner: false,
      theme: paymentTheme(),
      home: const PaymentScreen(),
    );
  }
}

enum CardBrand { visa, mastercard }

class PaymentCard {
  const PaymentCard(this.holder, this.last4, this.brand, {this.primary = false});

  final String holder;
  final String last4;
  final CardBrand brand;
  final bool primary;
}

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final List<PaymentCard> _cards = [
    const PaymentCard('Alex Parkinson', '6767', CardBrand.visa, primary: true),
    const PaymentCard('Alex Parkinson', '0089', CardBrand.mastercard),
  ];
  int _amountIndex = 2;
  PaymentCard? _paidWith;

  Future<void> _openSheet() async {
    final card = await showModalBottomSheet<PaymentCard>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PaymentMethodSheet(cards: _cards),
    );
    if (card != null) setState(() => _paidWith = card);
  }

  @override
  Widget build(BuildContext context) {
    const amounts = ['\$100', '\$200', 'Custom'];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Top up',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  for (var i = 0; i < amounts.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _amountIndex = i),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(56),
                          side: BorderSide(
                            color: i == _amountIndex
                                ? Colors.white
                                : Colors.white24,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(amounts[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              if (_paidWith != null)
                Text(
                  'Tanlangan karta: **** ${_paidWith!.last4}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              const Spacer(),
              SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: _openSheet,
                  style: FilledButton.styleFrom(
                    backgroundColor: kBlue,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Choose payment method',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaymentMethodSheet extends StatefulWidget {
  const PaymentMethodSheet({super.key, required this.cards});

  final List<PaymentCard> cards;

  @override
  State<PaymentMethodSheet> createState() => _PaymentMethodSheetState();
}

class _PaymentMethodSheetState extends State<PaymentMethodSheet> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Choose payment method',
                    style: TextStyle(
                      color: kTextDark,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: kTextGrey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < widget.cards.length; i++)
              _cardTile(widget.cards[i], i == _selected, () {
                setState(() => _selected = i);
              }),
            TextButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Yangi karta qo\'shish')),
              ),
              style: TextButton.styleFrom(
                foregroundColor: kBlue,
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(Icons.add),
              label: const Text(
                'Add new card',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F6EE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.verified_user, color: Color(0xFF16A34A), size: 28),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'We adhere entirely to the data security standards of '
                      'the payment card industry.',
                      style: TextStyle(
                        color: kTextDark,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: () =>
                    Navigator.pop(context, widget.cards[_selected]),
                style: FilledButton.styleFrom(
                  backgroundColor: kBlue,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Continue', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardTile(PaymentCard card, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? kSelectedBg : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _brandLogo(card.brand),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        card.holder,
                        style: const TextStyle(
                          color: kTextDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (card.primary) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD7E3FD),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Primary',
                            style: TextStyle(
                              color: kBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '**** ${card.last4}',
                    style: const TextStyle(color: kTextGrey, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (selected)
              const CircleAvatar(
                radius: 11,
                backgroundColor: kBlue,
                child: Icon(Icons.check, color: Colors.white, size: 15),
              ),
          ],
        ),
      ),
    );
  }

  Widget _brandLogo(CardBrand brand) {
    if (brand == CardBrand.visa) {
      return Container(
        width: 58,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF1A4FC1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'VISA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }
    return Container(
      width: 58,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: SizedBox(
          width: 28,
          height: 18,
          child: Stack(
            children: [
              Positioned(left: 0, child: _dot(const Color(0xFFEB001B))),
              Positioned(
                right: 0,
                child: _dot(const Color(0xFFF79E1B).withValues(alpha: 0.9)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
