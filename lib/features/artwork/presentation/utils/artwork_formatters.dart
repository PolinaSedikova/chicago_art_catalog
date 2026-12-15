import 'package:flutter/widgets.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';

extension ArtworkModelFormatting on ArtworkModel {
  String get initialLetter =>
      title.isNotEmpty ? title.characters.first.toUpperCase() : '?';

  String get subtitle => [?artistDisplay, ?dateDisplay].join(', ');
}
