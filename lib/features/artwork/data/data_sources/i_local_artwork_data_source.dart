import 'package:chicago_art_catalog/features/artwork/data/dto/stored_artwork_dto.dart';

/// Локальное хранилище записей каталога и избранного.
abstract interface class ILocalArtworkDataSource {
  Future<List<StoredArtworkDto>?> getPage({
    required int offset,
    required int limit,
  });

  Future<void> savePage({
    required int offset,
    required int limit,
    required List<StoredArtworkDto> items,
  });

  Future<StoredArtworkDto?> getArtwork(int id);

  Future<void> saveArtwork(StoredArtworkDto item);

  Future<List<StoredArtworkDto>> getFavorites();

  Future<void> saveFavorites(List<StoredArtworkDto> items);
}
