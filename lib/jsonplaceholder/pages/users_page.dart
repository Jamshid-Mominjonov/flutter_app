import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../network/api_service.dart';
import '../widgets.dart';
import 'user_actions_page.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.read<JsonPlaceholderApi>();
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: AsyncView<List<User>>(
        load: api.getUsers,
        builder: (context, users) => ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return ItemCard(
              leading: CircleBadge(text: user.initials),
              title: user.name,
              subtitle: user.email,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => UserActionsPage(user: user),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
