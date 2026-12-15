/// Результат экспорта файла.
///
/// Экран показывает сообщение при любом исходе, поэтому варианты перечислены
/// явно и обрабатываются через `switch`.
sealed class ExportResult {
  const ExportResult();
}

/// Файл записан на диск. [path] показывается пользователю.
final class SavedTo extends ExportResult {
  const SavedTo(this.path);

  final String path;
}

/// Файл передан браузеру как скачивание.
final class Downloaded extends ExportResult {
  const Downloaded();
}

/// Платформа не умеет сохранять файлы.
final class NotSupported extends ExportResult {
  const NotSupported();
}

/// Сохранить не удалось, [reason] показывается пользователю.
final class ExportFailed extends ExportResult {
  const ExportFailed(this.reason);

  final String reason;
}
