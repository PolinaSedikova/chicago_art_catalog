// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get catalogTitle => 'Art Institute of Chicago';

  @override
  String get searchHint => 'Search artworks or artists...';

  @override
  String get searchClear => 'Clear search';

  @override
  String get actionRefresh => 'Refresh';

  @override
  String emptySearchResult(String query) {
    return 'Nothing found for \"$query\"';
  }

  @override
  String get emptyCatalog => 'Catalog is empty';

  @override
  String get artistLabel => 'Artist';

  @override
  String get originLabel => 'Origin';

  @override
  String get dateLabel => 'Date';

  @override
  String get mediumLabel => 'Medium';

  @override
  String get relatedArtworksTitle => 'Other works by this artist';

  @override
  String get artworkNotFound => 'Artwork not found';

  @override
  String get switchThemeTooltip => 'Switch theme';

  @override
  String get switchLocaleTooltip => 'Switch language';

  @override
  String get noData => 'No data';

  @override
  String get errorNoConnection =>
      'No connection to the server. Check your internet';

  @override
  String get errorTimeout => 'The server took too long to respond';

  @override
  String get errorNotFound => 'This record does not exist';

  @override
  String errorServer(String code) {
    return 'Server error ($code)';
  }

  @override
  String get errorBadResponse => 'The server returned an unexpected response';

  @override
  String get actionRetry => 'Retry';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get favoritesEmpty =>
      'No favorites yet. Open an artwork and tap the star';

  @override
  String get actionOpenFavorites => 'Favorites';

  @override
  String get actionAddFavorite => 'Add to favorites';

  @override
  String get actionRemoveFavorite => 'Remove from favorites';

  @override
  String get actionExportFavorites => 'Export favorites';

  @override
  String get cacheBanner => 'No connection to the server. Showing saved data';

  @override
  String get selectArtworkHint => 'Select an artwork in the list';

  @override
  String get pageNotFound => 'This page does not exist';

  @override
  String exportSavedTo(String path) {
    return 'File saved: $path';
  }

  @override
  String get exportDownloaded =>
      'The file was handed to the browser, it is in the downloads';

  @override
  String get exportNotSupported =>
      'File export is not available on this platform';

  @override
  String exportFailed(String reason) {
    return 'Could not save the file: $reason';
  }
}
