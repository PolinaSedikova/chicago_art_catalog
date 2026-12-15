import 'package:chicago_art_catalog/features/artwork/data/dto/stored_artwork_dto.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';

extension ArtworkModelStoredMapper on ArtworkModel {
  StoredArtworkDto toStored({List<int> relatedIds = const []}) =>
      StoredArtworkDto(
        id: id,
        title: title,
        artistDisplay: artistDisplay,
        artistId: artistId,
        dateDisplay: dateDisplay,
        mediumDisplay: mediumDisplay,
        imageId: imageId,
        classificationTitle: classificationTitle,
        departmentTitle: departmentTitle,
        relatedIds: relatedIds,
      );
}

extension StoredArtworkDtoMapper on StoredArtworkDto {
  ArtworkModel toModel() => ArtworkModel(
    id: id,
    title: title,
    artistDisplay: artistDisplay,
    artistId: artistId,
    dateDisplay: dateDisplay,
    mediumDisplay: mediumDisplay,
    imageId: imageId,
    classificationTitle: classificationTitle,
    departmentTitle: departmentTitle,
  );
}
