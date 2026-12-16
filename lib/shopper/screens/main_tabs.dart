import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/shop_provider.dart';
import '../widgets/common.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _index = 0;

  static const _titles = ['Home', 'History', 'Profile'];

  @override
  Widget build(BuildContext context) {
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final likedCount =
        context.select<ShopProvider, int>((shop) => shop.likedProducts.length);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(_titles[_index]),
        leading: rootNavigator.canPop()
            ? IconButton(
                onPressed: rootNavigator.pop,
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        actions: const [CartIconButton(), SizedBox(width: 8)],
      ),
      body: IndexedStack(
        index: _index,
        children: const [HomeScreen(), HistoryScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: likedCount > 0,
              label: Text('$likedCount'),
              backgroundColor: kRed,
              child: const Icon(Icons.list_alt_outlined),
            ),
            selectedIcon: const Icon(Icons.list_alt),
            label: 'History',
          ),
          const NavigationDestination(
            icon: Icon(Icons.account_circle_outlined),
            selectedIcon: Icon(Icons.account_circle),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
