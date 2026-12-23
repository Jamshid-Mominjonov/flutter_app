import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'routes.dart';
import 'state.dart';
import 'widgets.dart';

void main() {
  runApp(const ShopinApp());
}

class ShopinApp extends StatelessWidget {
  const ShopinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: localeController,
      builder: (context, locale, _) => MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: shopinTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: (deviceLocale, supported) {
          for (final candidate in supported) {
            if (candidate.languageCode == deviceLocale?.languageCode) {
              return candidate;
            }
          }
          return const Locale('uz');
        },
        initialRoute: Routes.welcome,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
