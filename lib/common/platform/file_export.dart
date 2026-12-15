// Платформенная реализация экспорта выбирается на этапе компиляции:
// в браузере — `package:web`, на остальных платформах — `dart:io`.
export 'file_export_io.dart'
    if (dart.library.js_interop) 'file_export_web.dart';
export 'export_result.dart';
