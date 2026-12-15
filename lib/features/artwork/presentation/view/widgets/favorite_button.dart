import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/l10n/l10n_extensions.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/favorites/favorites_cubit.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.artwork});

  final ArtworkModel artwork;

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<FavoritesCubit>().contains(artwork.id);

    return IconButton(
      onPressed: () => context.read<FavoritesCubit>().toggle(artwork),
      tooltip: selected
          ? context.l10n.actionRemoveFavorite
          : context.l10n.actionAddFavorite,
      icon: Icon(selected ? Icons.star : Icons.star_border),
    );
  }
}
