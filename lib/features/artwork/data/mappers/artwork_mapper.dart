import 'package:chicago_art_catalog/features/artwork/data/dto/artwork_dto.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';

extension ArtworkDtoMapper on ArtworkDto {
  ArtworkModel toModel({List<int> relatedIds = const []}) {
    return ArtworkModel(
      id: id,
      title: _nonEmpty(title) ?? '#$id',
      artistDisplay: _nonEmpty(artistDisplay),
      dateDisplay: _nonEmpty(dateDisplay),
      mediumDisplay: _nonEmpty(mediumDisplay),
      imageId: _nonEmpty(imageId),
      artistId: artistId,
      classificationTitle: _nonEmpty(classificationTitle),
      departmentTitle: _nonEmpty(departmentTitle),
      relatedIds: relatedIds,
    );
  }
}

String? _nonEmpty(String? value) {
  final trimmed = value?.trim();
  return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
}
