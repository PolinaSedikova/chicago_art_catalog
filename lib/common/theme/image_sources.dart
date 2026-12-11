import 'package:flutter/foundation.dart';

abstract final class ImageSources {
  static const String _iiifBase = 'https://www.artic.edu/iiif/2';

  static String getArtworkImageUrl(String imageId) =>
      '$_iiifBase/$imageId/full/843,/0/default.jpg';

  /// На io-таргетах картинки отдаются только с `Referer`, в браузере же
  /// Referer либо подставляет сам движок (localhost → 403), либо он отключён
  /// политикой no-referrer. Поэтому на web сразу показываем заглушку и не
  /// тратим заведомо неудачный запрос.
  static Map<String, String>? get headers =>
      kIsWeb ? null : const {'Referer': 'https://www.artic.edu/'};

  static bool get canLoadImages => !kIsWeb;
}
