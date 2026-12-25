import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'network/api_service.dart';
import 'pages/users_page.dart';
import 'widgets.dart';

void main() {
  runApp(const JsonPlaceholderApp());
}

class JsonPlaceholderApp extends StatelessWidget {
  const JsonPlaceholderApp({super.key, this.api});

  final JsonPlaceholderApi? api;

  @override
  Widget build(BuildContext context) {
    return Provider<JsonPlaceholderApi>(
      create: (_) => api ?? JsonPlaceholderApi(),
      dispose: (_, api) => api.close(),
      child: MaterialApp(
        title: 'JSONPlaceholder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: kBorderBlue,
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
          ),
        ),
        home: const UsersPage(),
      ),
    );
  }
}
