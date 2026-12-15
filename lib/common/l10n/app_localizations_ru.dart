// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get catalogTitle => 'Институт искусств в Чикаго';

  @override
  String get searchHint => 'Поиск по названию или автору...';

  @override
  String get searchClear => 'Очистить поиск';

  @override
  String get actionRefresh => 'Обновить';

  @override
  String emptySearchResult(String query) {
    return 'Ничего не найдено по запросу «$query»';
  }

  @override
  String get emptyCatalog => 'Каталог пуст';

  @override
  String get artistLabel => 'Автор';

  @override
  String get originLabel => 'Происхождение';

  @override
  String get dateLabel => 'Дата создания';

  @override
  String get mediumLabel => 'Техника';

  @override
  String get relatedArtworksTitle => 'Другие работы этого автора';

  @override
  String get artworkNotFound => 'Экспонат не найден';

  @override
  String get switchThemeTooltip => 'Переключить тему';

  @override
  String get switchLocaleTooltip => 'Сменить язык';

  @override
  String get noData => 'Нет данных';

  @override
  String get errorNoConnection => 'Нет связи с сервером. Проверьте интернет';

  @override
  String get errorTimeout => 'Сервер долго не отвечает';

  @override
  String get errorNotFound => 'Такой записи нет';

  @override
  String errorServer(String code) {
    return 'Ошибка сервера ($code)';
  }

  @override
  String get errorBadResponse => 'Сервер прислал непонятный ответ';

  @override
  String get actionRetry => 'Повторить';

  @override
  String get favoritesTitle => 'Избранное';

  @override
  String get favoritesEmpty =>
      'В избранном пока пусто. Откройте работу и нажмите звезду';

  @override
  String get actionOpenFavorites => 'Избранное';

  @override
  String get actionAddFavorite => 'Добавить в избранное';

  @override
  String get actionRemoveFavorite => 'Убрать из избранного';

  @override
  String get actionExportFavorites => 'Экспортировать избранное';

  @override
  String get cacheBanner => 'Нет связи с сервером. Показаны сохранённые данные';

  @override
  String get selectArtworkHint => 'Выберите работу в списке';

  @override
  String get pageNotFound => 'Такой страницы нет';

  @override
  String exportSavedTo(String path) {
    return 'Файл сохранён: $path';
  }

  @override
  String get exportDownloaded => 'Файл отдан браузеру, он в загрузках';

  @override
  String get exportNotSupported => 'На этой платформе экспорт файла недоступен';

  @override
  String exportFailed(String reason) {
    return 'Не удалось сохранить файл: $reason';
  }
}
