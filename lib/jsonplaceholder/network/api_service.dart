import 'package:dio/dio.dart';

import '../models/models.dart';
import 'api_exception.dart';
import 'dio_client.dart';

class JsonPlaceholderApi {
  JsonPlaceholderApi({Dio? dio}) : _dio = dio ?? createDio();

  final Dio _dio;

  Future<List<T>> _getList<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        path,
        queryParameters: query,
      );
      return (response.data ?? [])
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<User>> getUsers() => _getList('/users', User.fromJson);

  Future<List<Post>> getPosts(int userId) =>
      _getList('/posts', Post.fromJson, query: {'userId': userId});

  Future<List<Comment>> getComments(int postId) =>
      _getList('/comments', Comment.fromJson, query: {'postId': postId});

  Future<List<Album>> getAlbums(int userId) =>
      _getList('/albums', Album.fromJson, query: {'userId': userId});

  Future<List<Photo>> getPhotos(List<int> albumIds) {
    if (albumIds.isEmpty) return Future.value([]);
    return _getList('/photos', Photo.fromJson, query: {'albumId': albumIds});
  }

  Future<List<Photo>> getUserPhotos(int userId) async {
    final albums = await getAlbums(userId);
    return getPhotos(albums.map((album) => album.id).toList());
  }

  Future<List<Todo>> getTodos(int userId) =>
      _getList('/todos', Todo.fromJson, query: {'userId': userId});

  void close() => _dio.close();
}
