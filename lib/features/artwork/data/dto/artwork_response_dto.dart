import 'package:json_annotation/json_annotation.dart';
import 'package:chicago_art_catalog/features/artwork/data/dto/artwork_dto.dart';

part 'artwork_response_dto.g.dart';

@JsonSerializable(checked: true)
final class ArtworkResponseDto {
  const ArtworkResponseDto({this.data});

  factory ArtworkResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ArtworkResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ArtworkResponseDtoToJson(this);

  final ArtworkDto? data;
}

@JsonSerializable(checked: true)
final class ArtworkSearchResponseDto {
  const ArtworkSearchResponseDto({this.pagination, this.data = const []});

  factory ArtworkSearchResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ArtworkSearchResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ArtworkSearchResponseDtoToJson(this);

  final ArtworkPaginationDto? pagination;

  final List<ArtworkDto> data;
}

@JsonSerializable(checked: true)
final class ArtworkPaginationDto {
  const ArtworkPaginationDto({
    this.total,
    this.limit,
    this.offset,
    this.totalPages,
    this.currentPage,
  });

  factory ArtworkPaginationDto.fromJson(Map<String, dynamic> json) =>
      _$ArtworkPaginationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ArtworkPaginationDtoToJson(this);

  final int? total;
  final int? limit;
  final int? offset;

  @JsonKey(name: 'total_pages')
  final int? totalPages;

  @JsonKey(name: 'current_page')
  final int? currentPage;
}
