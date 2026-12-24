import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'data/vocabulary_database.dart';
import 'state/vocabulary_controller.dart';
import 'ui/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final db = await VocabularyDatabase.open();
  runApp(MyEnglishVocabularyApp(database: db));
}

class MyEnglishVocabularyApp extends StatelessWidget {
  const MyEnglishVocabularyApp({super.key, required this.database});

  final VocabularyDatabase database;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VocabularyController(database)..load(),
      child: MaterialApp(
        title: 'My English Vocabulary',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
        home: const HomePage(),
      ),
    );
  }
}
