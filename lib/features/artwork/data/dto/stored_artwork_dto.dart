import 'package:json_annotation/json_annotation.dart';

part 'stored_artwork_dto.g.dart';

/// Запись, как она лежит в локальном хранилище.
///
/// Хранится целиком, чтобы избранное и открытая деталь читались без сети.
/// [relatedIds] нужны, чтобы после перезапуска без сети показать связанные
/// работы, уже сохранённые отдельными ключами.
@JsonSerializable(checked: true, createToJson: true, explicitToJson: true)
final class StoredArtworkDto {
  const StoredArtworkDto({
    required this.id,
    required this.title,
    this.artistDisplay,
    this.artistId,
    this.dateDisplay,
    this.mediumDisplay,
    this.imageId,
    this.classificationTitle,
    this.departmentTitle,
    this.relatedIds = const [],
  });

  factory StoredArtworkDto.fromJson(Map<String, dynamic> json) =>
      _$StoredArtworkDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredArtworkDtoToJson(this);

  final int id;
  final String title;

  @JsonKey(name: 'artist_display')
  final String? artistDisplay;

  @JsonKey(name: 'artist_id')
  final int? artistId;

  @JsonKey(name: 'date_display')
  final String? dateDisplay;

  @JsonKey(name: 'medium_display')
  final String? mediumDisplay;

  @JsonKey(name: 'image_id')
  final String? imageId;

  @JsonKey(name: 'classification_title')
  final String? classificationTitle;

  @JsonKey(name: 'department_title')
  final String? departmentTitle;

  @JsonKey(defaultValue: [])
  final List<int> relatedIds;
}
