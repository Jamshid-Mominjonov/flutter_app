import 'package:flutter/material.dart';

void main() {
  runApp(const DrawerApp());
}

const Color kGreen = Color(0xFF33B888);
const Color kLightGreen = Color(0xFF8FD8BD);
const Color kDrawerBg = Color(0xFFF8F9FB);
const Color kTextDark = Color(0xFF2B2B2B);

ThemeData drawerTheme() {
  return ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: kGreen));
}

class DrawerApp extends StatelessWidget {
  const DrawerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drawer',
      debugShowCheckedModeBanner: false,
      theme: drawerTheme(),
      home: const DrawerHomeScreen(),
    );
  }
}

class MenuItem {
  const MenuItem(this.title, this.icon);

  final String title;
  final IconData icon;
}

const List<MenuItem> kMainItems = [
  MenuItem('Home', Icons.home),
  MenuItem('Account (3)', Icons.currency_exchange),
  MenuItem('Wallets (2)', Icons.account_balance_wallet),
  MenuItem('Dashboard', Icons.pie_chart),
  MenuItem('Networks', Icons.hub),
];

const List<MenuItem> kBottomItems = [
  MenuItem('Settings', Icons.settings),
  MenuItem('Logout', Icons.radio_button_unchecked),
];

class DrawerHomeScreen extends StatefulWidget {
  const DrawerHomeScreen({super.key});

  @override
  State<DrawerHomeScreen> createState() => _DrawerHomeScreenState();
}

class _DrawerHomeScreenState extends State<DrawerHomeScreen> {
  int _selected = 0;

  void _select(int index) {
    Navigator.of(context).pop();
    setState(() => _selected = index);
  }

  void _onBottomItem(MenuItem item) {
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.title} bosildi')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = kMainItems[_selected];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kGreen,
        foregroundColor: Colors.white,
        title: Text(current.title),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text('Connected', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(current.icon, size: 80, color: kGreen),
            const SizedBox(height: 16),
            Text(
              current.title,
              style: const TextStyle(
                color: kTextDark,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: kDrawerBg,
      shape: const RoundedRectangleBorder(),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          for (var i = 0; i < kMainItems.length; i++)
            _drawerTile(
              kMainItems[i],
              selected: i == _selected,
              iconColor: kGreen,
              onTap: () => _select(i),
            ),
          const Spacer(),
          for (final item in kBottomItems)
            _drawerTile(
              item,
              iconColor: kLightGreen,
              onTap: () => _onBottomItem(item),
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: kGreen,
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.of(context).padding.top + 36,
        24,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.qr_code_2, size: 50, color: Colors.black),
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'My main account',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Icon(Icons.arrow_drop_down, color: Colors.white, size: 30),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '3524.14 SMC',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerTile(
    MenuItem item, {
    required Color iconColor,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Icon(item.icon, color: iconColor, size: 28),
      horizontalTitleGap: 32,
      title: Text(
        item.title,
        style: TextStyle(
          color: selected ? kGreen : kTextDark,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
