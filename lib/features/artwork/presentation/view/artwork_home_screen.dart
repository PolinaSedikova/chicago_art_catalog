import 'package:flutter/material.dart';
import 'package:chicago_art_catalog/common/layout/breakpoints.dart';
import 'package:chicago_art_catalog/common/l10n/l10n_extensions.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/artwork_list_screen.dart';

/// Маршрут `/`: в широком окне справа подсказка, в узком — сам список.
///
/// Так список существует ровно в одном экземпляре при любой ширине окна.
class ArtworkHomeScreen extends StatelessWidget {
  const ArtworkHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isExpanded(context)) return const ArtworkListScreen();

    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            context.l10n.selectArtworkHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
