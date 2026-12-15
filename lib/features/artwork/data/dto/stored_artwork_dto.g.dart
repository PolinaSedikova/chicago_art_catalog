// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_artwork_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredArtworkDto _$StoredArtworkDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'StoredArtworkDto',
  json,
  ($checkedConvert) {
    final val = StoredArtworkDto(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
      title: $checkedConvert('title', (v) => v as String),
      artistDisplay: $checkedConvert('artist_display', (v) => v as String?),
      artistId: $checkedConvert('artist_id', (v) => (v as num?)?.toInt()),
      dateDisplay: $checkedConvert('date_display', (v) => v as String?),
      mediumDisplay: $checkedConvert('medium_display', (v) => v as String?),
      imageId: $checkedConvert('image_id', (v) => v as String?),
      classificationTitle: $checkedConvert(
        'classification_title',
        (v) => v as String?,
      ),
      departmentTitle: $checkedConvert('department_title', (v) => v as String?),
      relatedIds: $checkedConvert(
        'relatedIds',
        (v) =>
            (v as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ??
            [],
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'artistDisplay': 'artist_display',
    'artistId': 'artist_id',
    'dateDisplay': 'date_display',
    'mediumDisplay': 'medium_display',
    'imageId': 'image_id',
    'classificationTitle': 'classification_title',
    'departmentTitle': 'department_title',
  },
);

Map<String, dynamic> _$StoredArtworkDtoToJson(StoredArtworkDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'artist_display': instance.artistDisplay,
      'artist_id': instance.artistId,
      'date_display': instance.dateDisplay,
      'medium_display': instance.mediumDisplay,
      'image_id': instance.imageId,
      'classification_title': instance.classificationTitle,
      'department_title': instance.departmentTitle,
      'relatedIds': instance.relatedIds,
    };
