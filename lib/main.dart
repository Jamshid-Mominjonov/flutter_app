import 'package:flutter/material.dart';

import 'furniture_slivers.dart' as furniture_slivers;
import 'login_flow.dart' as login_flow;
import 'merge_words.dart' as merge_words;
import 'task_planner.dart' as task_planner;
import 'tolki_chat.dart' as tolki_chat;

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
    title: 'Login Process',
    icon: Icons.login,
    theme: login_flow.loginTheme,
    home: login_flow.LoginScreen(),
  ),
  const Project(
    title: 'Tolki (telefon va SMS kod)',
    icon: Icons.sms_outlined,
    theme: tolki_chat.tolkiTheme,
    home: tolki_chat.TolkiStartScreen(),
  ),
  const Project(
    title: 'Merge Words (o\'yin)',
    icon: Icons.extension_outlined,
    theme: merge_words.mergeWordsTheme,
    home: merge_words.MergeWordsScreen(),
  ),
  const Project(
    title: 'Furniture (Slivers)',
    icon: Icons.chair_outlined,
    theme: furniture_slivers.furnitureTheme,
    home: furniture_slivers.FurnitureScreen(),
  ),
  const Project(
    title: 'Task Planner (super_sliver_list)',
    icon: Icons.event_note_outlined,
    theme: task_planner.taskPlannerTheme,
    home: task_planner.TaskPlannerScreen(),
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
