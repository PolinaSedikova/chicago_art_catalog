import 'package:json_annotation/json_annotation.dart';

part 'artwork_dto.g.dart';

@JsonSerializable(checked: true)
final class ArtworkDto {
  const ArtworkDto({
    required this.id,
    this.title,
    this.artistDisplay,
    this.artistId,
    this.artistTitle,
    this.dateDisplay,
    this.mediumDisplay,
    this.imageId,
    this.classificationTitle,
    this.departmentTitle,
  });

  factory ArtworkDto.fromJson(Map<String, dynamic> json) =>
      _$ArtworkDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ArtworkDtoToJson(this);

  final int id;
  final String? title;

  @JsonKey(name: 'artist_display')
  final String? artistDisplay;

  @JsonKey(name: 'artist_id')
  final int? artistId;

  @JsonKey(name: 'artist_title')
  final String? artistTitle;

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
}
