import 'package:flutter/material.dart';

import 'cart_checkout.dart' as cart_checkout;
import 'password_reset.dart' as password_reset;
import 'shopper_app.dart' as shopper_app;
import 'sign_in_up.dart' as sign_in_up;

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
    title: 'Cart, Checkout va Payment',
    icon: Icons.shopping_cart_checkout,
    theme: cart_checkout.cartCheckoutTheme,
    home: cart_checkout.CartScreen(),
    routeName: cart_checkout.kCartRoute,
  ),
  const Project(
    title: 'Sign In / Sign Up',
    icon: Icons.login,
    theme: sign_in_up.signInUpTheme,
    home: sign_in_up.SignInScreen(),
  ),
  const Project(
    title: 'Password Reset',
    icon: Icons.lock_reset,
    theme: password_reset.passwordResetTheme,
    home: password_reset.PasswordResetScreen(),
    routeName: password_reset.kResetStartRoute,
  ),
  const Project(
    title: 'Provider Shopper',
    icon: Icons.storefront_outlined,
    theme: shopper_app.shopperTheme,
    home: shopper_app.ShopperRoot(),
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
