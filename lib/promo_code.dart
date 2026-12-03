import 'package:flutter/material.dart';

void main() {
  runApp(const PromoCodeApp());
}

const Color kPink = Color(0xFFFF1F5A);
const Color kCoral = Color(0xFFFF6F61);
const Color kTextDark = Color(0xFF1A1A1A);
const Color kTextGrey = Color(0xFF8A8A8A);

ThemeData promoTheme() {
  return ThemeData(
    scaffoldBackgroundColor: const Color(0xFF2B2B2E),
    colorScheme: ColorScheme.fromSeed(seedColor: kPink),
  );
}

class PromoCodeApp extends StatelessWidget {
  const PromoCodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Promo code',
      debugShowCheckedModeBanner: false,
      theme: promoTheme(),
      home: const PromoScreen(),
    );
  }
}

class PromoScreen extends StatelessWidget {
  const PromoScreen({super.key});

  void _showSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDDDDD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const PromoContent(),
            ],
          ),
        ),
      ),
    );
  }

  void _showDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Stack(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 32, 24, 28),
              child: PromoContent(),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: kTextGrey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotification(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.white,
          padding: EdgeInsets.zero,
          elevation: 8,
          duration: const Duration(seconds: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          content: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 72,
                    color: kPink,
                    child: const Icon(
                      Icons.card_giftcard,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(14, 14, 0, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'We have a Gift For You',
                            style: TextStyle(
                              color: kTextDark,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
                            style: TextStyle(color: kTextGrey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: IconButton(
                      onPressed: messenger.hideCurrentSnackBar,
                      icon: const Icon(Icons.close, color: kTextGrey, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2E),
        foregroundColor: Colors.white,
        title: const Text('Concerts'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            const Icon(Icons.card_giftcard, color: kCoral, size: 72),
            const SizedBox(height: 16),
            const Text(
              'Promo kod oynasini qanday ko\'rsatamiz?',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 32),
            _button('Bottom sheet', () => _showSheet(context)),
            const SizedBox(height: 12),
            _button('Dialog', () => _showDialog(context)),
            const SizedBox(height: 12),
            _button('Notification', () => _showNotification(context)),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _button(String text, VoidCallback onPressed) {
    return SizedBox(
      height: 50,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: kPink,
          shape: const StadiumBorder(),
        ),
        child: Text(text),
      ),
    );
  }
}

class PromoContent extends StatelessWidget {
  const PromoContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const GiftIllustration(),
        const SizedBox(height: 20),
        const Text(
          'Have a Promo Code?',
          style: TextStyle(
            color: kTextDark,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Please login to redeem\nyour promo code',
          textAlign: TextAlign.center,
          style: TextStyle(color: kTextGrey, fontSize: 13),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: 160,
          height: 40,
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: kPink,
              shape: const StadiumBorder(),
            ),
            child: const Text('Login'),
          ),
        ),
      ],
    );
  }
}

class GiftIllustration extends StatelessWidget {
  const GiftIllustration({super.key});

  static const List<Offset> _sparkles = [
    Offset(10, 30),
    Offset(30, 8),
    Offset(60, 0),
    Offset(92, 6),
    Offset(112, 26),
    Offset(4, 64),
    Offset(118, 60),
    Offset(20, 92),
    Offset(104, 94),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      height: 120,
      child: Stack(
        children: [
          for (final offset in _sparkles)
            Positioned(
              left: offset.dx,
              top: offset.dy,
              child: Transform.rotate(
                angle: offset.dx / 40,
                child: Container(
                  width: 2,
                  height: 10,
                  decoration: BoxDecoration(
                    color: kCoral.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            ),
          const Center(
            child: Icon(Icons.card_giftcard, color: kCoral, size: 72),
          ),
        ],
      ),
    );
  }
}
