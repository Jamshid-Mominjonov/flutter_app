import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../network/api_service.dart';
import '../widgets.dart';

class CommentsPage extends StatelessWidget {
  const CommentsPage({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final api = context.read<JsonPlaceholderApi>();
    return Scaffold(
      appBar: AppBar(title: const Text('Comment of Post')),
      body: AsyncView<List<Comment>>(
        load: () => api.getComments(post.id),
        builder: (context, comments) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Text(post.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(post.body, style: Theme.of(context).textTheme.bodySmall),
            const Divider(height: 32),
            for (final comment in comments)
              ItemCard(
                leading: CircleBadge(text: comment.email[0].toUpperCase()),
                title: comment.name,
                subtitle: comment.email,
                extra: comment.body,
              ),
          ],
        ),
      ),
    );
  }
}
