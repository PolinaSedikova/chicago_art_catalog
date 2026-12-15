import 'dart:convert';

import 'package:chicago_art_catalog/features/artwork/data/data_sources/i_local_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/dto/stored_artwork_dto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ключи и форматы хранения собраны в одном месте.
///
/// - `page_<offset>_<limit>` — сохранённая страница каталога;
/// - `entry_<id>` — открытая деталь (вместе со списком связанных id);
/// - `favorites` — избранные записи целиком.
final class LocalArtworkDataSource implements ILocalArtworkDataSource {
  LocalArtworkDataSource(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const String _favoritesKey = 'favorites';

  static String _pageKey(int offset, int limit) => 'page_${offset}_$limit';
  static String _entryKey(int id) => 'entry_$id';

  @override
  Future<List<StoredArtworkDto>?> getPage({
    required int offset,
    required int limit,
  }) => _readList(_pageKey(offset, limit));

  @override
  Future<void> savePage({
    required int offset,
    required int limit,
    required List<StoredArtworkDto> items,
  }) => _writeList(_pageKey(offset, limit), items);

  @override
  Future<StoredArtworkDto?> getArtwork(int id) async {
    final json = await _prefs.getString(_entryKey(id));
    if (json == null) return null;
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return StoredArtworkDto.fromJson(map);
    } on Object {
      // Повреждённая или несовместимая запись считается отсутствующей.
      return null;
    }
  }

  @override
  Future<void> saveArtwork(StoredArtworkDto item) =>
      _prefs.setString(_entryKey(item.id), jsonEncode(item.toJson()));

  @override
  Future<List<StoredArtworkDto>> getFavorites() async =>
      await _readList(_favoritesKey) ?? [];

  @override
  Future<void> saveFavorites(List<StoredArtworkDto> items) =>
      _writeList(_favoritesKey, items);

  Future<List<StoredArtworkDto>?> _readList(String key) async {
    final json = await _prefs.getString(key);
    if (json == null) return null;
    try {
      final list = jsonDecode(json) as List<dynamic>;
      return [
        for (final item in list)
          StoredArtworkDto.fromJson(item as Map<String, dynamic>),
      ];
    } on Object {
      return null;
    }
  }

  Future<void> _writeList(String key, List<StoredArtworkDto> items) => _prefs
      .setString(key, jsonEncode([for (final item in items) item.toJson()]));
}
