import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/i_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/mappers/artwork_mapper.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_artwork_repository.dart';

final class ArtworkRepository implements IArtworkRepository {
  const ArtworkRepository(this._dataSource);

  static const int _relatedLimit = 6;
  static const int _relatedCount = 3;

  final IArtworkDataSource _dataSource;

  @override
  Future<List<ArtworkModel>> getArtworks({
    required int offset,
    required int limit,
  }) async {
    final response = await _dataSource.search(offset: offset, limit: limit);
    return [for (final artwork in response.data) artwork.toModel()];
  }

  @override
  Future<List<ArtworkModel>> searchArtworks(
    String query, {
    int offset = 0,
    int limit = 10,
  }) async {
    final response = await _dataSource.search(
      query: query,
      offset: offset,
      limit: limit,
    );
    return [for (final artwork in response.data) artwork.toModel()];
  }

  @override
  Future<ArtworkModel> getArtwork(int id) =>
      _loadArtwork(id, includeRelated: true);

  @override
  Future<List<ArtworkModel>> getArtworksByIds(List<int> ids) async {
    if (ids.isEmpty) return const [];
    return Future.wait([for (final id in ids) _loadArtwork(id)]);
  }

  Future<ArtworkModel> _loadArtwork(
    int id, {
    bool includeRelated = false,
  }) async {
    final response = await _dataSource.getArtwork(id);
    final artwork = response.data;
    if (artwork == null) {
      throw const BadResponseException();
    }

    var relatedIds = const <int>[];
    if (includeRelated) {
      final artistId = artwork.artistId;
      if (artistId != null) {
        try {
          final related = await _dataSource.getByArtist(
            artistId,
            limit: _relatedLimit,
          );
          relatedIds = [
            for (final item in related.data)
              if (item.id != artwork.id) item.id,
          ].take(_relatedCount).toList();
        } on LoadException {
          relatedIds = const [];
        }
      }
    }

    return artwork.toModel(relatedIds: relatedIds);
  }
}
