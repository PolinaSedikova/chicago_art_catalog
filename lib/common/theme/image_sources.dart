import 'package:flutter/foundation.dart';

abstract final class ImageSources {
  static const String _iiifBase = 'https://www.artic.edu/iiif/2';

  static String getArtworkImageUrl(String imageId) =>
      '$_iiifBase/$imageId/full/843,/0/default.jpg';

  /// AIC отдаёт картинки только при «непустом» Referer: без него и с
  /// `Referer: http://localhost/...` сервер отвечает 403. На io-таргетах
  /// заголовок задаём руками, в браузере Referer подставляет сам движок.
  static Map<String, String>? get headers =>
      kIsWeb ? null : const {'Referer': 'https://www.artic.edu/'};

  /// На web из localhost картинка гарантированно получит 403, поэтому не
  /// отправляем заведомо неудачный запрос и сразу показываем заглушку.
  static bool get canLoadImages {
    if (!kIsWeb) return true;
    final host = Uri.base.host;
    return host != 'localhost' && host != '127.0.0.1';
  }
}
