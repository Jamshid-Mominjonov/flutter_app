import 'package:freezed_annotation/freezed_annotation.dart';

part 'photo.freezed.dart';
part 'photo.g.dart';

@freezed
abstract class Photo with _$Photo {
  const Photo._();

  const factory Photo({
    required int id,
    required int albumId,
    required String title,
    required String url,
    required String thumbnailUrl,
  }) = _Photo;

  factory Photo.fromJson(Map<String, dynamic> json) => _$PhotoFromJson(json);

  int get colorValue {
    final hex = url.split('/').last;
    final value = int.tryParse(hex, radix: 16) ?? 0x9E9E9E;
    return 0xFF000000 | value;
  }
}
