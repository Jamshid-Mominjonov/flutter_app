import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'shopper/providers/shop_provider.dart';
import 'shopper/screens/main_tabs.dart';

void main() {
  runApp(const ShopperApp());
}

ThemeData shopperTheme() {
  return ThemeData(
    scaffoldBackgroundColor: const Color(0xFFFAFAFA),
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF43A047)),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      foregroundColor: Color(0xFF1C1C1C),
      elevation: 0,
    ),
  );
}

class ShopperApp extends StatelessWidget {
  const ShopperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Provider Shopper',
      debugShowCheckedModeBanner: false,
      theme: shopperTheme(),
      home: const ShopperRoot(),
    );
  }
}

class ShopperRoot extends StatefulWidget {
  const ShopperRoot({super.key});

  @override
  State<ShopperRoot> createState() => _ShopperRootState();
}

class _ShopperRootState extends State<ShopperRoot> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ShopProvider(),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final handled = await _navigatorKey.currentState?.maybePop() ?? false;
          if (!handled && context.mounted) {
            final root = Navigator.of(context);
            if (root.canPop()) {
              root.pop();
            } else {
              SystemNavigator.pop();
            }
          }
        },
        child: Navigator(
          key: _navigatorKey,
          onGenerateRoute: (_) =>
              MaterialPageRoute(builder: (_) => const MainTabs()),
        ),
      ),
    );
  }
}
