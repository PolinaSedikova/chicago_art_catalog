import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/i_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/mappers/artwork_mapper.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_details_model.dart';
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

  /// Деталь и связанные — два запроса: запись по id и работы того же автора.
  /// Ответ поиска по автору уже содержит все поля, поэтому каждая связанная
  /// работа не догружается отдельно.
  @override
  Future<ArtworkDetailsModel> getArtworkDetails(int id) async {
    final response = await _dataSource.getArtwork(id);
    final artwork = response.data;
    if (artwork == null) {
      throw const BadResponseException();
    }

    var related = const <ArtworkModel>[];
    final artistId = artwork.artistId;
    if (artistId != null) {
      try {
        final relatedResponse = await _dataSource.getByArtist(
          artistId,
          limit: _relatedLimit,
        );
        related = [
          for (final item in relatedResponse.data)
            if (item.id != artwork.id) item.toModel(),
        ].take(_relatedCount).toList();
      } on LoadException {
        related = const [];
      }
    }

    return ArtworkDetailsModel(artwork: artwork.toModel(), related: related);
  }
}
