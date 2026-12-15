import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';

/// Страница каталога вместе с признаком «прочитана из хранилища».
final class ArtworkPageModel {
  const ArtworkPageModel({required this.items, this.fromCache = false});

  final List<ArtworkModel> items;
  final bool fromCache;
}
