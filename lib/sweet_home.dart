import 'package:flutter/material.dart';

void main() {
  runApp(const SweetHomeApp());
}

const Color kTextBlack = Color(0xFF1A1A1A);
const Color kTextGrey = Color(0xFF6B6B6B);

ThemeData sweetHomeTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF4A825)),
  );
}

class SweetHomeApp extends StatelessWidget {
  const SweetHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Sweet Home',
      debugShowCheckedModeBanner: false,
      theme: sweetHomeTheme(),
      home: const SweetHomeScreen(),
    );
  }
}

class SweetPage {
  const SweetPage(this.title, this.emoji, this.caption);

  final String title;
  final String emoji;
  final String caption;
}

const List<SweetPage> kPages = [
  SweetPage('Home', '🏡', 'My Sweet Home'),
  SweetPage('Animals', '🐔', 'My Sweet Animals'),
  SweetPage('Plants', '🌻', 'My Sweet Plants'),
  SweetPage('Profile', '🧑‍🌾', 'My Sweet Profile'),
];

class SweetHomeScreen extends StatefulWidget {
  const SweetHomeScreen({super.key});

  @override
  State<SweetHomeScreen> createState() => _SweetHomeScreenState();
}

class _SweetHomeScreenState extends State<SweetHomeScreen> {
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Text(
          kPages[_current].title,
          style: const TextStyle(
            color: kTextBlack,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: IndexedStack(
        index: _current,
        children: kPages.map((page) => _PageBody(page: page)).toList(),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
        ),
        child: BottomNavigationBar(
          currentIndex: _current,
          onTap: (index) => setState(() => _current = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: kTextBlack,
          unselectedItemColor: kTextGrey,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          items: kPages
              .map(
                (page) => BottomNavigationBarItem(
                  icon: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(page.emoji, style: const TextStyle(fontSize: 24)),
                  ),
                  label: page.title,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});

  final SweetPage page;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(page.emoji, style: const TextStyle(fontSize: 110)),
          const SizedBox(height: 24),
          Text(
            page.caption,
            style: const TextStyle(
              color: kTextBlack,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 60),
        ],
      ),
    );
  }
}
