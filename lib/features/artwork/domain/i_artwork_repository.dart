import 'artwork_details_model.dart';
import 'artwork_model.dart';
import 'artwork_page_model.dart';

abstract interface class IArtworkRepository {
  Future<ArtworkPageModel> getArtworks({
    required int offset,
    required int limit,
  });

  Future<List<ArtworkModel>> searchArtworks(
    String query, {
    int offset = 0,
    int limit = 10,
  });

  Future<ArtworkDetailsModel> getArtworkDetails(int id);
}
