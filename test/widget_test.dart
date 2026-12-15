import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:chicago_art_catalog/common/l10n/app_localizations.dart';
import 'package:chicago_art_catalog/common/l10n/locale_cubit.dart';
import 'package:chicago_art_catalog/common/layout/adaptive_shell.dart';
import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/common/platform/export_result.dart';
import 'package:chicago_art_catalog/common/settings/settings_storage.dart';
import 'package:chicago_art_catalog/common/theme/theme_cubit.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_details_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_page_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_artwork_repository.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_favorites_repository.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/list/artwork_list_cubit.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/artwork_detail_screen.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/artwork_list_screen.dart';

const _seurat = ArtworkModel(
  id: 27992,
  title: 'A Sunday on La Grande Jatte',
  artistDisplay: 'Georges Seurat',
  dateDisplay: '1884/86',
  mediumDisplay: 'Oil on canvas',
  artistId: 40810,
);

const _seuratStudy = ArtworkModel(
  id: 61616,
  title: 'Oil Sketch for La Grande Jatte',
  artistDisplay: 'Georges Seurat',
  dateDisplay: '1884',
  mediumDisplay: 'Oil on panel',
  artistId: 40810,
);

const _buddha = ArtworkModel(
  id: 21023,
  title: 'Buddha Shakyamuni Seated in Meditation (Dhyanamudra)',
  artistDisplay: 'India\nNagapattinam, Tamil Nadu',
  dateDisplay: 'Chola period, about 12th century',
  mediumDisplay: 'Granite',
);

class _FakeArtworkRepository implements IArtworkRepository {
  _FakeArtworkRepository(
    this.artworks, {
    this.failuresBeforeSuccess = 0,
    this.fromCache = false,
  });

  final List<ArtworkModel> artworks;
  final int failuresBeforeSuccess;
  final bool fromCache;

  int _detailCalls = 0;

  @override
  Future<ArtworkPageModel> getArtworks({
    required int offset,
    required int limit,
  }) async => ArtworkPageModel(
    items: artworks.skip(offset).take(limit).toList(),
    fromCache: fromCache,
  );

  @override
  Future<List<ArtworkModel>> searchArtworks(
    String query, {
    int offset = 0,
    int limit = 10,
  }) async {
    final normalized = query.trim().toLowerCase();
    final matches = artworks
        .where((artwork) => artwork.title.toLowerCase().contains(normalized))
        .toList();
    return matches.skip(offset).take(limit).toList();
  }

  @override
  Future<ArtworkDetailsModel> getArtworkDetails(int id) async {
    _detailCalls++;
    if (_detailCalls <= failuresBeforeSuccess) {
      throw const NoConnectionException();
    }
    final artwork = artworks.firstWhere((item) => item.id == id);
    return ArtworkDetailsModel(
      artwork: artwork,
      related: artworks
          .where((item) => item.id != artwork.id)
          .toList(growable: false),
    );
  }
}

class _FakeFavoritesRepository implements IFavoritesRepository {
  _FakeFavoritesRepository([List<ArtworkModel> initial = const []])
    : _items = [...initial];

  final List<ArtworkModel> _items;

  @override
  Future<List<ArtworkModel>> getAll() async => List.of(_items);

  @override
  Future<void> saveAll(List<ArtworkModel> items) async {
    _items
      ..clear()
      ..addAll(items);
  }

  @override
  Future<ExportResult> export(List<ArtworkModel> items) async =>
      const Downloaded();
}

late SettingsStorage _settings;

Widget _localized(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

Widget _listHost(IArtworkRepository repository) {
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => LocaleCubit(_settings)),
      BlocProvider(create: (_) => ThemeCubit(_settings)),
      BlocProvider(create: (_) => ArtworkListCubit(repository)..load()),
    ],
    child: _localized(const ArtworkListScreen()),
  );
}

Widget _detailHost(
  IArtworkRepository repository,
  int id, {
  IFavoritesRepository? favorites,
}) {
  return RepositoryProvider<IArtworkRepository>.value(
    value: repository,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LocaleCubit(_settings)),
        BlocProvider(create: (_) => ThemeCubit(_settings)),
        BlocProvider(
          create: (_) =>
              FavoritesCubit(favorites ?? _FakeFavoritesRepository())..load(),
        ),
      ],
      child: _localized(ArtworkDetailScreen(artworkId: id)),
    ),
  );
}

Widget _shellHost(IArtworkRepository repository) {
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => LocaleCubit(_settings)),
      BlocProvider(create: (_) => ThemeCubit(_settings)),
      BlocProvider(create: (_) => ArtworkListCubit(repository)..load()),
    ],
    child: _localized(
      const AdaptiveShell(child: Scaffold(body: Text('detail pane'))),
    ),
  );
}

void main() {
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    _settings = await SettingsStorage.create();
  });

  testWidgets('список показывает данные из репозитория', (tester) async {
    await tester.pumpWidget(_listHost(_FakeArtworkRepository([_seurat])));
    await tester.pumpAndSettle();

    expect(find.text('A Sunday on La Grande Jatte'), findsOneWidget);
    expect(find.text('Georges Seurat'), findsOneWidget);
  });

  testWidgets('пустой ответ показывает сообщение пустого каталога', (
    tester,
  ) async {
    await tester.pumpWidget(_listHost(_FakeArtworkRepository(const [])));
    await tester.pumpAndSettle();

    expect(find.text('Catalog is empty'), findsOneWidget);
  });

  testWidgets('сохранённые данные помечаются плашкой', (tester) async {
    await tester.pumpWidget(
      _listHost(_FakeArtworkRepository([_seurat], fromCache: true)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No connection to the server. Showing saved data'),
      findsOneWidget,
    );
    expect(find.text('A Sunday on La Grande Jatte'), findsOneWidget);
  });

  testWidgets('деталь открывается вместе со связанными работами', (
    tester,
  ) async {
    await tester.pumpWidget(
      _detailHost(
        _FakeArtworkRepository(const [_seurat, _seuratStudy]),
        _seurat.id,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A Sunday on La Grande Jatte'), findsWidgets);
    expect(find.text('Georges Seurat'), findsOneWidget);
    expect(find.text('Oil Sketch for La Grande Jatte'), findsOneWidget);
  });

  testWidgets('для работы без автора показывается происхождение', (
    tester,
  ) async {
    await tester.pumpWidget(
      _detailHost(_FakeArtworkRepository(const [_buddha]), _buddha.id),
    );
    await tester.pumpAndSettle();

    expect(find.text('Origin'), findsOneWidget);
    expect(find.text('Artist'), findsNothing);
    expect(find.text('India\nNagapattinam, Tamil Nadu'), findsOneWidget);
  });

  testWidgets('ошибка детали показывает «Повторить», затем загружает данные', (
    tester,
  ) async {
    await tester.pumpWidget(
      _detailHost(
        _FakeArtworkRepository(const [_seurat], failuresBeforeSuccess: 1),
        _seurat.id,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No connection to the server. Check your internet'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('A Sunday on La Grande Jatte'), findsWidgets);
  });

  test('избранное сохраняется между запусками', () async {
    final favorites = _FakeFavoritesRepository();
    final first = FavoritesCubit(favorites);
    await first.toggle(_seurat);
    expect(first.contains(_seurat.id), isTrue);
    await first.close();

    final second = FavoritesCubit(favorites);
    await second.load();
    expect(second.state.single.id, _seurat.id);

    await second.toggle(_seurat);
    expect(second.contains(_seurat.id), isFalse);
    await second.close();
  });

  testWidgets('широкое окно показывает список и маршрут рядом', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_shellHost(_FakeArtworkRepository([_seurat])));
    await tester.pumpAndSettle();

    expect(find.text('A Sunday on La Grande Jatte'), findsOneWidget);
    expect(find.text('detail pane'), findsOneWidget);
  });

  testWidgets('узкое окно показывает только текущий маршрут', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_shellHost(_FakeArtworkRepository([_seurat])));
    await tester.pumpAndSettle();

    expect(find.text('A Sunday on La Grande Jatte'), findsNothing);
    expect(find.text('detail pane'), findsOneWidget);
  });
}
