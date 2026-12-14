import 'package:flutter/material.dart';

import 'ball_explicit_builtin.dart' as ball_explicit_builtin;
import 'ball_explicit_custom.dart' as ball_explicit_custom;
import 'ball_implicit_builtin.dart' as ball_implicit_builtin;
import 'ball_implicit_custom.dart' as ball_implicit_custom;
import 'heart_explicit_builtin.dart' as heart_explicit_builtin;
import 'heart_explicit_custom.dart' as heart_explicit_custom;
import 'heart_implicit_builtin.dart' as heart_implicit_builtin;
import 'heart_implicit_custom.dart' as heart_implicit_custom;
import 'shopin_flow.dart' as shopin_flow;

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
    title: '1. Koptok: built-in implicit',
    icon: Icons.sports_soccer,
    theme: ball_implicit_builtin.implicitBuiltInTheme,
    home: ball_implicit_builtin.ImplicitBuiltInScreen(),
  ),
  const Project(
    title: '2. Koptok: custom implicit',
    icon: Icons.tune,
    theme: ball_implicit_custom.implicitCustomTheme,
    home: ball_implicit_custom.ImplicitCustomScreen(),
  ),
  const Project(
    title: '3. Koptok: built-in explicit',
    icon: Icons.play_circle_outline,
    theme: ball_explicit_builtin.explicitBuiltInTheme,
    home: ball_explicit_builtin.ExplicitBuiltInScreen(),
  ),
  const Project(
    title: '4. Koptok: custom explicit',
    icon: Icons.auto_graph,
    theme: ball_explicit_custom.explicitCustomTheme,
    home: ball_explicit_custom.ExplicitCustomScreen(),
  ),
  const Project(
    title: '5. Yurak: built-in implicit',
    icon: Icons.favorite_border,
    theme: heart_implicit_builtin.heartImplicitBuiltInTheme,
    home: heart_implicit_builtin.HeartImplicitBuiltInScreen(),
  ),
  const Project(
    title: '6. Yurak: custom implicit',
    icon: Icons.favorite,
    theme: heart_implicit_custom.heartImplicitCustomTheme,
    home: heart_implicit_custom.HeartImplicitCustomScreen(),
  ),
  const Project(
    title: '7. Yurak: built-in explicit',
    icon: Icons.monitor_heart_outlined,
    theme: heart_explicit_builtin.heartExplicitBuiltInTheme,
    home: heart_explicit_builtin.HeartExplicitBuiltInScreen(),
  ),
  const Project(
    title: '8. Yurak: custom explicit',
    icon: Icons.monitor_heart,
    theme: heart_explicit_custom.heartExplicitCustomTheme,
    home: heart_explicit_custom.HeartExplicitCustomScreen(),
  ),
  const Project(
    title: '9. Shopin: Welcome va Product',
    icon: Icons.shopping_bag_outlined,
    theme: shopin_flow.shopinTheme,
    home: shopin_flow.WelcomeScreen(),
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
