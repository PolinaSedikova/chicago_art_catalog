import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/l10n/l10n_extensions.dart';
import 'package:chicago_art_catalog/common/platform/export_result.dart';
import 'package:chicago_art_catalog/common/widgets/app_scaffold.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/widgets/artwork_card.dart';

/// Раздел «Избранное»: читает только локальное хранилище,
/// поэтому работает без сети.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<FavoritesCubit, List<ArtworkModel>>(
      builder: (context, items) => AppScaffold(
        title: Text(l10n.favoritesTitle),
        actions: [
          IconButton(
            onPressed: items.isEmpty ? null : () => _export(context),
            tooltip: l10n.actionExportFavorites,
            icon: const Icon(Icons.file_download_outlined),
          ),
        ],
        body: items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.favoritesEmpty,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) =>
                    ArtworkCard(artwork: items[index]),
              ),
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final result = await context.read<FavoritesCubit>().export();

    if (!context.mounted) return;

    final message = switch (result) {
      SavedTo(:final path) => l10n.exportSavedTo(path),
      Downloaded() => l10n.exportDownloaded,
      NotSupported() => l10n.exportNotSupported,
      ExportFailed(:final reason) => l10n.exportFailed(reason),
    };
    messenger.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 8)),
    );
  }
}
