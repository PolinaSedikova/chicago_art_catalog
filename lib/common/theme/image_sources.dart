import 'package:flutter/foundation.dart';

abstract final class ImageSources {
  static const String _iiifBase = 'https://www.artic.edu/iiif/2';

  static String getArtworkImageUrl(String imageId) =>
      '$_iiifBase/$imageId/full/843,/0/default.jpg';

  /// AIC отдаёт картинки только при «непустом» Referer не с локальной машины.
  /// На io-таргетах заголовок задаём руками; в браузере Referer подставляет
  /// движок, поэтому картинки доступны только на реальном домене (на localhost
  /// из index.html включена политика no-referrer).
  static Map<String, String>? get headers =>
      kIsWeb ? null : const {'Referer': 'https://www.artic.edu/'};

  static bool get canLoadImages {
    if (!kIsWeb) return true;
    final host = Uri.base.host;
    return host != 'localhost' && host != '127.0.0.1';
  }
}
