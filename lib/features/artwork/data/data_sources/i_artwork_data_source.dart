import 'package:chicago_art_catalog/features/artwork/data/dto/artwork_response_dto.dart';

abstract interface class IArtworkDataSource {
  Future<ArtworkSearchResponseDto> search({
    String? query,
    required int offset,
    required int limit,
  });

  Future<ArtworkSearchResponseDto> getByArtist(
    int artistId, {
    required int limit,
  });

  Future<ArtworkResponseDto> getArtwork(int id);
}
