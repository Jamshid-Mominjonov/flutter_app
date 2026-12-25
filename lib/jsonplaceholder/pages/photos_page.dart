import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../network/api_service.dart';
import '../widgets.dart';

class PhotosPage extends StatelessWidget {
  const PhotosPage.ofUser({super.key, required User this.user}) : album = null;

  const PhotosPage.ofAlbum({super.key, required Album this.album})
    : user = null;

  final User? user;
  final Album? album;

  @override
  Widget build(BuildContext context) {
    final api = context.read<JsonPlaceholderApi>();
    final album = this.album;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('Photos'),
            if (album != null)
              Text(
                album.title,
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
      body: AsyncView<List<Photo>>(
        load: () => album != null
            ? api.getPhotos([album.id])
            : api.getUserPhotos(user!.id),
        builder: (context, photos) => GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.9,
          ),
          itemCount: photos.length,
          itemBuilder: (context, index) => PhotoTile(
            photo: photos[index],
            onTap: () => _showPhoto(context, photos[index]),
          ),
        ),
      ),
    );
  }

  void _showPhoto(BuildContext context, Photo photo) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: PhotoImage(url: photo.url, color: Color(photo.colorValue)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(photo.title, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

class PhotoTile extends StatelessWidget {
  const PhotoTile({super.key, required this.photo, required this.onTap});

  final Photo photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: PhotoImage(
                    url: photo.thumbnailUrl,
                    color: Color(photo.colorValue),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Text(
                  photo.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PhotoImage extends StatelessWidget {
  const PhotoImage({super.key, required this.url, required this.color});

  final String url;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: color,
      child: const Center(child: Icon(Icons.image, color: Colors.white70)),
    );
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (_, _, _) => placeholder,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}
