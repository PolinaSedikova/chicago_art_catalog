import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/i_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/i_local_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/mappers/artwork_mapper.dart';
import 'package:chicago_art_catalog/features/artwork/data/mappers/stored_artwork_mapper.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_details_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_page_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_artwork_repository.dart';

/// Решает, откуда взять данные: из сети или из локального хранилища.
///
/// Каждая успешно загруженная страница и открытая деталь сразу сохраняются,
/// поэтому после перезапуска без сети каталог и детали остаются доступны.
final class ArtworkRepository implements IArtworkRepository {
  const ArtworkRepository(this._network, this._local);

  static const int _relatedLimit = 6;
  static const int _relatedCount = 3;

  final IArtworkDataSource _network;
  final ILocalArtworkDataSource _local;

  @override
  Future<ArtworkPageModel> getArtworks({
    required int offset,
    required int limit,
  }) async {
    try {
      final response = await _network.search(offset: offset, limit: limit);
      final items = [for (final artwork in response.data) artwork.toModel()];
      await _savePage(offset: offset, limit: limit, items: items);
      return ArtworkPageModel(items: items);
    } on LoadException catch (error) {
      if (!_isOffline(error)) rethrow;
      final cached = await _local.getPage(offset: offset, limit: limit);
      if (cached == null) rethrow;
      return ArtworkPageModel(
        items: [for (final item in cached) item.toModel()],
        fromCache: true,
      );
    }
  }

  /// Результаты произвольного поиска не сохраняются: без сети показываем ошибку.
  @override
  Future<List<ArtworkModel>> searchArtworks(
    String query, {
    int offset = 0,
    int limit = 10,
  }) async {
    final response = await _network.search(
      query: query,
      offset: offset,
      limit: limit,
    );
    return [for (final artwork in response.data) artwork.toModel()];
  }

  /// Сеть, а при её отсутствии — сохранённая копия открытой ранее детали.
  ///
  /// Связанные работы сохраняются отдельными ключами, поэтому без сети
  /// показываются те, что уже были загружены.
  @override
  Future<ArtworkDetailsModel> getArtworkDetails(int id) async {
    try {
      final response = await _network.getArtwork(id);
      final artwork = response.data;
      if (artwork == null) {
        throw const BadResponseException();
      }

      var related = const <ArtworkModel>[];
      final artistId = artwork.artistId;
      if (artistId != null) {
        try {
          final relatedResponse = await _network.getByArtist(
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

      final model = artwork.toModel();
      await _saveDetails(model, related);
      return ArtworkDetailsModel(artwork: model, related: related);
    } on LoadException catch (error) {
      if (!_isOffline(error)) rethrow;
      final cached = await _local.getArtwork(id);
      if (cached == null) rethrow;

      final related = <ArtworkModel>[];
      for (final relatedId in cached.relatedIds) {
        final item = await _local.getArtwork(relatedId);
        if (item != null) related.add(item.toModel());
      }
      return ArtworkDetailsModel(artwork: cached.toModel(), related: related);
    }
  }

  bool _isOffline(LoadException error) =>
      error is NoConnectionException || error is TimeoutLoadException;

  Future<void> _savePage({
    required int offset,
    required int limit,
    required List<ArtworkModel> items,
  }) async {
    try {
      await _local.savePage(
        offset: offset,
        limit: limit,
        items: [for (final item in items) item.toStored()],
      );
    } on Object {
      // Ошибка записи не должна скрывать уже полученные данные.
    }
  }

  Future<void> _saveDetails(
    ArtworkModel artwork,
    List<ArtworkModel> related,
  ) async {
    try {
      await _local.saveArtwork(
        artwork.toStored(relatedIds: [for (final item in related) item.id]),
      );
      for (final item in related) {
        await _local.saveArtwork(item.toStored());
      }
    } on Object {
      // Ошибка записи не должна скрывать уже полученные данные.
    }
  }
}
