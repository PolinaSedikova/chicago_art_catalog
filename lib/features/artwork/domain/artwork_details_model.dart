import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';

/// Запись вместе со связанными работами: репозиторий отдаёт их одним
/// результатом, чтобы экран не догружал каждую связанную работу отдельно.
final class ArtworkDetailsModel {
  const ArtworkDetailsModel({required this.artwork, this.related = const []});

  final ArtworkModel artwork;
  final List<ArtworkModel> related;
}
