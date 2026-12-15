import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/l10n/app_localizations.dart';
import 'package:chicago_art_catalog/common/l10n/locale_cubit.dart';
import 'package:chicago_art_catalog/common/navigation/app_router.dart';
import 'package:chicago_art_catalog/common/network/dio_client.dart';
import 'package:chicago_art_catalog/common/settings/settings_storage.dart';
import 'package:chicago_art_catalog/common/theme/app_theme.dart';
import 'package:chicago_art_catalog/common/theme/theme_cubit.dart';
import 'package:chicago_art_catalog/features/artwork/data/api/artwork_api.dart';
import 'package:chicago_art_catalog/features/artwork/data/artwork_repository.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/local_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/network_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/favorites_repository.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_artwork_repository.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_favorites_repository.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/list/artwork_list_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChicagoArtApp extends StatelessWidget {
  const ChicagoArtApp({super.key, required this.settings});

  final SettingsStorage settings;

  @override
  Widget build(BuildContext context) {
    final local = LocalArtworkDataSource(SharedPreferencesAsync());

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<IArtworkRepository>(
          create: (_) => ArtworkRepository(
            NetworkArtworkDataSource(ArtworkApi(DioClient.create())),
            local,
          ),
        ),
        RepositoryProvider<IFavoritesRepository>(
          create: (_) => FavoritesRepository(local),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(settings)),
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(settings)),
          BlocProvider<ArtworkListCubit>(
            create: (context) =>
                ArtworkListCubit(context.read<IArtworkRepository>())..load(),
          ),
          BlocProvider<FavoritesCubit>(
            create: (context) =>
                FavoritesCubit(context.read<IFavoritesRepository>())..load(),
          ),
        ],
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state;
    final locale = context.watch<LocaleCubit>().state;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.catalogTitle,
      routerConfig: appRouter,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
