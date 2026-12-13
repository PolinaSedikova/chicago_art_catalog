import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chicago_art_catalog/common/l10n/app_localizations.dart';
import 'package:chicago_art_catalog/common/l10n/locale_cubit.dart';
import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/common/theme/theme_cubit.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_details_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_artwork_repository.dart';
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

class _FakeArtworkRepository implements IArtworkRepository {
  _FakeArtworkRepository(this.artworks, {this.failuresBeforeSuccess = 0});

  final List<ArtworkModel> artworks;
  final int failuresBeforeSuccess;

  int _detailCalls = 0;

  @override
  Future<List<ArtworkModel>> getArtworks({
    required int offset,
    required int limit,
  }) async => artworks.skip(offset).take(limit).toList();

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
      BlocProvider(create: (_) => LocaleCubit()),
      BlocProvider(create: (_) => ThemeCubit()),
      BlocProvider(create: (_) => ArtworkListCubit(repository)..load()),
    ],
    child: _localized(const ArtworkListScreen()),
  );
}

Widget _detailHost(IArtworkRepository repository, int id) {
  return RepositoryProvider<IArtworkRepository>.value(
    value: repository,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(create: (_) => ThemeCubit()),
      ],
      child: _localized(ArtworkDetailScreen(artworkId: id)),
    ),
  );
}

void main() {
  testWidgets('список показывает данные из репозитория', (tester) async {
    await tester.pumpWidget(_listHost(_FakeArtworkRepository([_seurat])));
    await tester.pumpAndSettle();

    expect(find.text('A Sunday on La Grande Jatte'), findsOneWidget);
    expect(find.text('Georges Seurat'), findsOneWidget);
  });

  testWidgets('пустой ответ показывает сообщение вместо списка', (
    tester,
  ) async {
    await tester.pumpWidget(_listHost(_FakeArtworkRepository(const [])));
    await tester.pumpAndSettle();

    expect(find.text('Catalog is empty'), findsOneWidget);
  });

  testWidgets('деталь приходит вместе со связанными работами', (tester) async {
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

  testWidgets('ошибка сети показывает «Повторить», повтор загружает деталь', (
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
}
