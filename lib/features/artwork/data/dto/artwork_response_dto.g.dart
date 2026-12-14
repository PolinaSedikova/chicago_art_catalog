// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artwork_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArtworkResponseDto _$ArtworkResponseDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ArtworkResponseDto', json, ($checkedConvert) {
      final val = ArtworkResponseDto(
        data: $checkedConvert(
          'data',
          (v) =>
              v == null ? null : ArtworkDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ArtworkResponseDtoToJson(ArtworkResponseDto instance) =>
    <String, dynamic>{'data': instance.data};

ArtworkSearchResponseDto _$ArtworkSearchResponseDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ArtworkSearchResponseDto', json, ($checkedConvert) {
  final val = ArtworkSearchResponseDto(
    pagination: $checkedConvert(
      'pagination',
      (v) => v == null
          ? null
          : ArtworkPaginationDto.fromJson(v as Map<String, dynamic>),
    ),
    data: $checkedConvert(
      'data',
      (v) =>
          (v as List<dynamic>?)
              ?.map((e) => ArtworkDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    ),
  );
  return val;
});

Map<String, dynamic> _$ArtworkSearchResponseDtoToJson(
  ArtworkSearchResponseDto instance,
) => <String, dynamic>{
  'pagination': instance.pagination,
  'data': instance.data,
};

ArtworkPaginationDto _$ArtworkPaginationDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ArtworkPaginationDto',
  json,
  ($checkedConvert) {
    final val = ArtworkPaginationDto(
      total: $checkedConvert('total', (v) => (v as num?)?.toInt()),
      limit: $checkedConvert('limit', (v) => (v as num?)?.toInt()),
      offset: $checkedConvert('offset', (v) => (v as num?)?.toInt()),
      totalPages: $checkedConvert('total_pages', (v) => (v as num?)?.toInt()),
      currentPage: $checkedConvert('current_page', (v) => (v as num?)?.toInt()),
    );
    return val;
  },
  fieldKeyMap: const {
    'totalPages': 'total_pages',
    'currentPage': 'current_page',
  },
);

Map<String, dynamic> _$ArtworkPaginationDtoToJson(
  ArtworkPaginationDto instance,
) => <String, dynamic>{
  'total': instance.total,
  'limit': instance.limit,
  'offset': instance.offset,
  'total_pages': instance.totalPages,
  'current_page': instance.currentPage,
};
