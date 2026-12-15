import 'dart:js_interop';

import 'package:chicago_art_catalog/common/platform/export_result.dart';
import 'package:web/web.dart' as web;

/// Отдаёт файл браузеру как скачивание: пользователь находит его в загрузках.
Future<ExportResult> exportTextFile(String fileName, String content) async {
  try {
    final blob = web.Blob(
      [content.toJS].toJS,
      web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    web.HTMLAnchorElement()
      ..href = url
      ..download = fileName
      ..click();
    Future<void>.delayed(
      const Duration(seconds: 1),
      () => web.URL.revokeObjectURL(url),
    );
    return const Downloaded();
  } on Object catch (error) {
    return ExportFailed(error.toString());
  }
}
