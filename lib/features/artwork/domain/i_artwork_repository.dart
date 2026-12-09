import 'artwork_model.dart';

abstract interface class IArtworkRepository {
  Future<List<ArtworkModel>> getArtworks({
    required int offset,
    required int limit,
  });

  Future<List<ArtworkModel>> searchArtworks(
    String query, {
    int offset = 0,
    int limit = 10,
  });

  Future<ArtworkModel> getArtwork(int id);

  Future<List<ArtworkModel>> getArtworksByIds(List<int> ids);
}
