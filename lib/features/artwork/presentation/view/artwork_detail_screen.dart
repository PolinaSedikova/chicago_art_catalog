import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/l10n/l10n_extensions.dart';
import 'package:chicago_art_catalog/common/theme/image_sources.dart';
import 'package:chicago_art_catalog/common/widgets/app_scaffold.dart';
import 'package:chicago_art_catalog/common/widgets/load_error_view.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_artwork_repository.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/detail/artwork_detail_bloc.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/detail/artwork_detail_event.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/detail/artwork_detail_state.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/utils/artwork_formatters.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/widgets/favorite_button.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/widgets/related_artworks_section.dart';

class ArtworkDetailScreen extends StatelessWidget {
  final int artworkId;

  const ArtworkDetailScreen({super.key, required this.artworkId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ArtworkDetailBloc(context.read<IArtworkRepository>())
            ..add(ArtworkDetailOpened(artworkId)),
      child: const _ArtworkDetailView(),
    );
  }
}

class _ArtworkDetailView extends StatelessWidget {
  const _ArtworkDetailView();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: BlocBuilder<ArtworkDetailBloc, ArtworkDetailState>(
        builder: (context, state) => Text(
          state is ArtworkDetailLoaded ? state.artwork.title : '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      actions: [
        BlocBuilder<ArtworkDetailBloc, ArtworkDetailState>(
          builder: (context, state) => switch (state) {
            ArtworkDetailLoaded(:final artwork) => FavoriteButton(
              artwork: artwork,
            ),
            _ => const SizedBox.shrink(),
          },
        ),
      ],
      body: BlocBuilder<ArtworkDetailBloc, ArtworkDetailState>(
        builder: (context, state) => switch (state) {
          ArtworkDetailLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          ArtworkDetailNotFound() => Center(
            child: Text(context.l10n.artworkNotFound),
          ),
          ArtworkDetailFailure(:final id, :final error) => LoadErrorView(
            error: error,
            onRetry: () =>
                context.read<ArtworkDetailBloc>().add(ArtworkDetailRetried(id)),
          ),
          ArtworkDetailLoaded(:final artwork, :final related) => _DetailContent(
            artwork: artwork,
            related: related,
          ),
        },
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.artwork, required this.related});

  final ArtworkModel artwork;
  final List<ArtworkModel> related;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ArtworkImage(artwork: artwork),
          const SizedBox(height: 20),
          Text(
            artwork.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (artwork.artistId != null)
            _AttributeTile(
              label: l10n.artistLabel,
              value: artwork.artistDisplay ?? l10n.noData,
            ),
          if (artwork.artistId == null && artwork.artistDisplay != null)
            _AttributeTile(
              label: l10n.originLabel,
              value: artwork.artistDisplay!,
            ),
          _AttributeTile(
            label: l10n.dateLabel,
            value: artwork.dateDisplay ?? l10n.noData,
          ),
          _AttributeTile(
            label: l10n.mediumLabel,
            value: artwork.mediumDisplay ?? l10n.noData,
          ),
          RelatedArtworksSection(relatedArtworks: related),
        ],
      ),
    );
  }
}

class _AttributeTile extends StatelessWidget {
  final String label;
  final String value;

  const _AttributeTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtworkImage extends StatelessWidget {
  const _ArtworkImage({required this.artwork});

  final ArtworkModel artwork;

  @override
  Widget build(BuildContext context) {
    final imageId = artwork.imageId;

    if (imageId == null || !ImageSources.canLoadImages) {
      return _ImagePlaceholder(artwork: artwork);
    }

    return Semantics(
      button: true,
      label: artwork.title,
      child: MouseRegion(
        cursor: SystemMouseCursors.zoomIn,
        child: GestureDetector(
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(
              builder: (_) => _FullScreenImage(artwork: artwork),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 420,
            child: Image.network(
              ImageSources.getArtworkImageUrl(imageId),
              headers: ImageSources.headers,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  _ImagePlaceholder(artwork: artwork),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.artwork});

  final ArtworkModel artwork;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Text(
        artwork.initialLetter,
        style: theme.textTheme.displayLarge?.copyWith(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _FullScreenImage extends StatelessWidget {
  const _FullScreenImage({required this.artwork});

  final ArtworkModel artwork;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          artwork.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          child: Center(
            child: Image.network(
              ImageSources.getArtworkImageUrl(artwork.imageId!),
              headers: ImageSources.headers,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.broken_image_outlined,
                color: Colors.white54,
                size: 64,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
