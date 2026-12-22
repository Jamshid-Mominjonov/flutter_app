import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import 'cart_screens.dart';
import 'state.dart';

const Color kIndigo = Color(0xFF3B33C7);
const Color kNavy = Color(0xFF2B2A8C);
const Color kPeach = Color(0xFFFDE9DC);
const Color kOrange = Color(0xFFFF6B3D);
const Color kYellow = Color(0xFFFFB81C);
const Color kTextDark = Color(0xFF1C1C28);
const Color kTextGrey = Color(0xFF8E8E9A);
const Color kLine = Color(0xFFE6E0EA);
const Color kStar = Color(0xFFFFB81C);

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

String formatPrice(BuildContext context, double value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat.currency(locale: locale, symbol: '\$', decimalDigits: 0)
      .format(value);
}

ThemeData shopinTheme() {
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

class Validators {
  Validators(this.l10n);

  final AppLocalizations l10n;

  String? required(String? value) =>
      (value ?? '').trim().isEmpty ? l10n.fieldRequired : null;

  String? email(String? value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim())
          ? null
          : l10n.invalidEmail;

  String? password(String? value, {int min = 6}) =>
      (value ?? '').length >= min ? null : l10n.passwordTooShort(min);
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key, this.color = kTextDark});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<String>(
      tooltip: l10n.language,
      icon: Icon(Icons.language, color: color),
      onSelected: (code) =>
          localeController.use(code == 'system' ? null : Locale(code)),
      itemBuilder: (context) => [
        for (final entry in const [
          ('uz', '🇺🇿', 'O\'zbekcha'),
          ('en', '🇬🇧', 'English'),
          ('ru', '🇷🇺', 'Русский'),
        ])
          CheckedPopupMenuItem(
            value: entry.$1,
            checked: localeController.value?.languageCode == entry.$1 ||
                (localeController.value == null && current == entry.$1),
            child: Text('${entry.$2}  ${entry.$3}'),
          ),
        const PopupMenuDivider(),
        CheckedPopupMenuItem(
          value: 'system',
          checked: localeController.value == null,
          child: Text(l10n.systemLanguage),
        ),
      ],
    );
  }
}

class BackTextButton extends StatelessWidget {
  const BackTextButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => Navigator.maybePop(context),
      style: TextButton.styleFrom(foregroundColor: kTextDark),
      icon: const Icon(Icons.arrow_back_ios_new, size: 16),
      label: Text(context.l10n.back, overflow: TextOverflow.ellipsis),
    );
  }
}

AppBar backAppBar(
  BuildContext context, {
  Color background = Colors.white,
  List<Widget> actions = const [],
}) {
  return AppBar(
    backgroundColor: background,
    surfaceTintColor: background,
    automaticallyImplyLeading: false,
    leadingWidth: 110,
    leading: Navigator.of(context).canPop() ? const BackTextButton() : null,
    actions: [...actions, const LanguageButton(), const SizedBox(width: 4)],
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.subtitle,
  });

  final String text;
  final String? subtitle;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: kIndigo,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: subtitle == null
            ? Text(text, textAlign: TextAlign.center)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(text, style: const TextStyle(fontSize: 12)),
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

InputDecoration lineDecoration(String label, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(color: kTextGrey, fontSize: 13),
    floatingLabelStyle: const TextStyle(color: kIndigo),
    enabledBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: kLine),
    ),
    focusedBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: kIndigo, width: 2),
    ),
  );
}

class Stars extends StatelessWidget {
  const Stars({super.key, required this.rating, this.size = 14});

  final int rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(
            i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
            color: kStar,
            size: size,
          ),
      ],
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

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: shop,
      builder: (context, _) => IconButton(
        tooltip: context.l10n.yourCart,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CartScreen()),
        ),
        icon: Badge(
          isLabelVisible: shop.count > 0,
          backgroundColor: kIndigo,
          label: Text('${shop.count}'),
          child: const Icon(Icons.shopping_cart_outlined),
        ),
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(title, style: const TextStyle(fontSize: 17)),
      content: Text(message, style: const TextStyle(color: kTextGrey)),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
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

class Blob extends StatelessWidget {
  const Blob({
    super.key,
    required this.color,
    required this.width,
    required this.height,
    this.angle = 0,
  });

  final Color color;
  final double width;
  final double height;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(width / 2),
        ),
      ),
    );
  }
}
