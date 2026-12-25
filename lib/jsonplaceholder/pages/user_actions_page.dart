import 'package:flutter/material.dart';

import '../models/models.dart';
import 'albums_page.dart';
import 'photos_page.dart';
import 'posts_page.dart';
import 'todos_page.dart';

class UserActionsPage extends StatelessWidget {
  const UserActionsPage({super.key, required this.user});

  final User user;

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        'Posts',
        Icons.article_outlined,
        const Color(0xFFCC4ACB),
        PostsPage(user: user),
      ),
      (
        'Albums',
        Icons.photo_album_outlined,
        const Color(0xFF00897B),
        AlbumsPage(user: user),
      ),
      (
        'Todos',
        Icons.checklist,
        const Color(0xFFA066E8),
        TodosPage(user: user),
      ),
      (
        'Photos',
        Icons.photo_library_outlined,
        const Color(0xFF3399FF),
        PhotosPage.ofUser(user: user),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('User actions')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(
            '@${user.username} · ${user.email}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            children: [
              for (final (label, icon, color, page) in actions)
                Material(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _open(context, page),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: Colors.white, size: 36),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
