import 'package:flutter/material.dart';

void main() {
  runApp(const BottomNavApp());
}

const Color kPurple = Color(0xFF7B4DFF);

ThemeData bottomNavTheme() {
  return ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: kPurple));
}

class BottomNavApp extends StatelessWidget {
  const BottomNavApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bottom Navigation',
      debugShowCheckedModeBanner: false,
      theme: bottomNavTheme(),
      home: const BottomNavScreen(),
    );
  }
}

class NavItem {
  const NavItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

const List<NavItem> kNavItems = [
  NavItem('Home', Icons.home),
  NavItem('Search', Icons.search),
  NavItem('Inbox', Icons.inbox),
  NavItem('Favorite', Icons.favorite),
  NavItem('Account', Icons.person),
  NavItem('Setting', Icons.settings),
];

class BottomNavScreen extends StatelessWidget {
  const BottomNavScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPurple,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          children: [
            for (var count = 6; count >= 2; count--) ...[
              NavBarCard(items: kNavItems.take(count).toList()),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}

class NavBarCard extends StatefulWidget {
  const NavBarCard({super.key, required this.items});

  final List<NavItem> items;

  @override
  State<NavBarCard> createState() => _NavBarCardState();
}

class _NavBarCardState extends State<NavBarCard> {
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          children: [
            BottomNavigationBar(
              currentIndex: _current,
              onTap: (index) => setState(() => _current = index),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              elevation: 0,
              selectedItemColor: Colors.black,
              unselectedItemColor: const Color(0xFF6B6B6B),
              selectedFontSize: 12,
              unselectedFontSize: 12,
              iconSize: 24,
              items: widget.items
                  .map(
                    (item) => BottomNavigationBarItem(
                      icon: Icon(item.icon),
                      label: item.label,
                    ),
                  )
                  .toList(),
            ),
            Container(
              width: 120,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
