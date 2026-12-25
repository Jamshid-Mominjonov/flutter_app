import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../network/api_service.dart';
import '../widgets.dart';
import 'photos_page.dart';

class AlbumsPage extends StatelessWidget {
  const AlbumsPage({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final api = context.read<JsonPlaceholderApi>();
    return Scaffold(
      appBar: AppBar(title: const Text('Albums')),
      body: AsyncView<List<Album>>(
        load: () => api.getAlbums(user.id),
        builder: (context, albums) => ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: albums.length,
          itemBuilder: (context, index) {
            final album = albums[index];
            return ItemCard(
              leading: CircleBadge(text: '${album.id}'),
              title: album.title,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PhotosPage.ofAlbum(album: album),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
