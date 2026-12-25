import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../network/api_service.dart';
import '../widgets.dart';
import 'comments_page.dart';

class PostsPage extends StatelessWidget {
  const PostsPage({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final api = context.read<JsonPlaceholderApi>();
    return Scaffold(
      appBar: AppBar(title: const Text('Post of User')),
      body: AsyncView<List<Post>>(
        load: () => api.getPosts(user.id),
        builder: (context, posts) => posts.isEmpty
            ? const EmptyView(text: "Postlar yo'q")
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return ItemCard(
                    leading: CircleBadge(text: '${post.id}'),
                    title: post.title,
                    subtitle: post.body,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CommentsPage(post: post),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
