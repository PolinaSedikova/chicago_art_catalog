import 'package:chicago_art_catalog/common/platform/file_export.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/i_local_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/mappers/stored_artwork_mapper.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_favorites_repository.dart';

/// Избранное хранит записи целиком, поэтому читается без сети.
final class FavoritesRepository implements IFavoritesRepository {
  const FavoritesRepository(this._local);

  final ILocalArtworkDataSource _local;

  static const String _fileName = 'chicago_art_favorites.csv';

  @override
  Future<List<ArtworkModel>> getAll() async => [
    for (final item in await _local.getFavorites()) item.toModel(),
  ];

  @override
  Future<void> saveAll(List<ArtworkModel> items) =>
      _local.saveFavorites([for (final item in items) item.toStored()]);

  @override
  Future<ExportResult> export(List<ArtworkModel> items) =>
      exportTextFile(_fileName, buildFavoritesCsv(items));
}

/// Собирает читаемый CSV: одна запись — одна строка.
///
/// В `artist_display` из API приходит перевод строки между именем и
/// национальностью, поэтому переносы схлопываются в запятую.
String buildFavoritesCsv(List<ArtworkModel> items) {
  final lines = [
    'id,title,artist,date,medium,classification,department',
    for (final item in items)
      [
        _csvCell(item.id.toString()),
        _csvCell(item.title),
        _csvCell(item.artistDisplay),
        _csvCell(item.dateDisplay),
        _csvCell(item.mediumDisplay),
        _csvCell(item.classificationTitle),
        _csvCell(item.departmentTitle),
      ].join(','),
  ];
  return '${lines.join('\n')}\n';
}

String _csvCell(String? value) {
  if (value == null) return '';
  final normalized = value.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ', ').trim();
  if (normalized.isEmpty) return '';
  if (normalized.contains(',') ||
      normalized.contains('"') ||
      normalized.contains('\n') ||
      normalized.contains('\r')) {
    return '"${normalized.replaceAll('"', '""')}"';
  }
  return normalized;
}
