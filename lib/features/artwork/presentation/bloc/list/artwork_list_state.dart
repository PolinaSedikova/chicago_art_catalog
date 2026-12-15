import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';

sealed class ArtworkListState {
  const ArtworkListState({required this.query});

  final String query;
}

final class ArtworkListLoading extends ArtworkListState {
  const ArtworkListLoading({required super.query});
}

final class ArtworkListLoaded extends ArtworkListState {
  const ArtworkListLoaded({
    required super.query,
    required this.items,
    required this.hasMore,
    this.fromCache = false,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<ArtworkModel> items;
  final bool hasMore;

  /// Страница прочитана из локального хранилища: сеть недоступна.
  final bool fromCache;
  final bool isLoadingMore;
  final LoadException? loadMoreError;
}

final class ArtworkListFailure extends ArtworkListState {
  const ArtworkListFailure({required super.query, required this.error});

  final LoadException error;
}
