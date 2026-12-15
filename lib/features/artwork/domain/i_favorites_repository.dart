import 'package:chicago_art_catalog/common/platform/export_result.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';

abstract interface class IFavoritesRepository {
  Future<List<ArtworkModel>> getAll();

  Future<void> saveAll(List<ArtworkModel> items);

  Future<ExportResult> export(List<ArtworkModel> items);
}
