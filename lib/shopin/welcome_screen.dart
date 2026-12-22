import 'package:flutter/material.dart';

import 'auth_screens.dart';
import 'cart_screens.dart';
import 'product_screens.dart';
import 'state.dart';
import 'widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _explore(BuildContext context) {
    final next = shop.signedIn ? const ProductListScreen() : const SignInScreen();
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(name: shop.signedIn ? kProductListRoute : null),
        builder: (_) => next,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: kPeach,
      body: Stack(
        children: [
          const Positioned(
            top: -40,
            right: -30,
            child: Blob(color: kOrange, width: 150, height: 160),
          ),
          const Positioned(
            top: 120,
            left: -60,
            child: Blob(color: Color(0xFFFAD6C4), width: 180, height: 220),
          ),
          const Positioned(
            bottom: 120,
            right: -40,
            child: Blob(color: Color(0xFFF8D2BF), width: 160, height: 260),
          ),
          const Positioned(
            bottom: 70,
            left: -30,
            child: Blob(color: kYellow, width: 170, height: 150, angle: -0.5),
          ),
          SafeArea(
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.topRight,
                  child: LanguageButton(color: kNavy),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
                    child: Column(
                      children: [
                        const Spacer(flex: 3),
                        Text(
                          l10n.appTitle.toUpperCase(),
                          style: const TextStyle(
                            color: kNavy,
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 12,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          l10n.welcomeTagline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: kNavy, fontSize: 22),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.welcomeSubtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: kNavy,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const Spacer(flex: 4),
                        PrimaryButton(
                          text: l10n.explore,
                          onPressed: () => _explore(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
