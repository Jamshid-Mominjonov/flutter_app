import 'package:flutter/material.dart';

import 'bottom_nav.dart' as bottom_nav;
import 'chip_styles.dart' as chip_styles;
import 'chips_screen.dart' as chips_screen;
import 'contrast_web.dart' as contrast_web;
import 'create_task.dart' as create_task;
import 'drawer_app.dart' as drawer_app;
import 'payment_method.dart' as payment_method;
import 'pick_amenities.dart' as pick_amenities;
import 'plan_department.dart' as plan_department;
import 'promo_code.dart' as promo_code;
import 'select_members.dart' as select_members;
import 'shoes_shop.dart' as shoes_shop;
import 'sweet_home.dart' as sweet_home;
import 'twitter_drawer.dart' as twitter_drawer;

void main() {
  runApp(const MyApp());
}

class Project {
  const Project({
    required this.title,
    required this.icon,
    required this.theme,
    required this.home,
    this.routeName,
  });

  final String title;
  final IconData icon;
  final ThemeData Function() theme;
  final Widget home;
  final String? routeName;
}

final List<Project> kProjects = [
  const Project(
    title: 'Shoes shop user flow',
    icon: Icons.shopping_bag_outlined,
    theme: shoes_shop.shoesTheme,
    home: shoes_shop.ShoesScreen(),
    routeName: shoes_shop.ShoesScreen.routeName,
  ),
  const Project(
    title: 'Drawer',
    icon: Icons.menu,
    theme: drawer_app.drawerTheme,
    home: drawer_app.DrawerHomeScreen(),
  ),
  const Project(
    title: 'Twitter Drawer',
    icon: Icons.flutter_dash,
    theme: twitter_drawer.twitterTheme,
    home: twitter_drawer.TwitterHomeScreen(),
  ),
  const Project(
    title: 'Bottom Navigation Bar',
    icon: Icons.space_dashboard_outlined,
    theme: bottom_nav.bottomNavTheme,
    home: bottom_nav.BottomNavScreen(),
  ),
  const Project(
    title: 'My Sweet Home',
    icon: Icons.cottage_outlined,
    theme: sweet_home.sweetHomeTheme,
    home: sweet_home.SweetHomeScreen(),
  ),
  const Project(
    title: 'Contrast',
    icon: Icons.contrast,
    theme: contrast_web.contrastTheme,
    home: contrast_web.ContrastScreen(),
  ),
  const Project(
    title: 'Chip styles',
    icon: Icons.style_outlined,
    theme: chip_styles.chipStylesTheme,
    home: chip_styles.ChipStylesScreen(),
  ),
  const Project(
    title: 'Chips',
    icon: Icons.label_outline,
    theme: chips_screen.chipsTheme,
    home: chips_screen.ChipsScreen(),
  ),
  const Project(
    title: 'Create new task',
    icon: Icons.add_task,
    theme: create_task.createTaskTheme,
    home: create_task.TasksScreen(),
  ),
  const Project(
    title: 'Choose payment method',
    icon: Icons.credit_card,
    theme: payment_method.paymentTheme,
    home: payment_method.PaymentScreen(),
  ),
  const Project(
    title: 'Pick Amenities (Dropdown)',
    icon: Icons.arrow_drop_down_circle_outlined,
    theme: pick_amenities.amenitiesTheme,
    home: pick_amenities.PickAmenitiesScreen(),
  ),
  const Project(
    title: 'Pro Plan & Department',
    icon: Icons.local_shipping_outlined,
    theme: plan_department.planTheme,
    home: plan_department.PlanDepartmentScreen(),
  ),
  const Project(
    title: 'Promo Code',
    icon: Icons.card_giftcard,
    theme: promo_code.promoTheme,
    home: promo_code.PromoScreen(),
  ),
  const Project(
    title: 'Select members',
    icon: Icons.group_add_outlined,
    theme: select_members.selectMembersTheme,
    home: select_members.SelectMembersScreen(),
  ),
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Flutter vazifalar',
      debugShowCheckedModeBanner: false,
      home: ProjectsScreen(),
    );
  }
}

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  void _open(BuildContext context, Project project) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(name: project.routeName),
        builder: (_) => Theme(data: project.theme(), child: project.home),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter vazifalar')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: kProjects.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final project = kProjects[index];
          return Card(
            child: ListTile(
              leading: Icon(project.icon),
              title: Text(project.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(context, project),
            ),
          );
        },
      ),
    );
  }
}
