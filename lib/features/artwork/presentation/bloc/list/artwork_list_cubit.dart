import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_artwork_repository.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/list/artwork_list_state.dart';

class ArtworkListCubit extends Cubit<ArtworkListState> {
  ArtworkListCubit(this._repository)
    : super(const ArtworkListLoading(query: ''));

  static const int _pageSize = 10;
  static const Duration _searchDelay = Duration(milliseconds: 400);

  final IArtworkRepository _repository;

  Timer? _searchTimer;
  int _loadedCount = 0;

  Future<void> load() => _load('');

  Future<void> retry() => _load(state.query);

  void search(String query) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, () => _load(query.trim()));
  }

  void clearSearch() => search('');

  Future<void> loadMore() async {
    final current = state;
    if (current is! ArtworkListLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    emit(
      ArtworkListLoaded(
        query: current.query,
        items: current.items,
        hasMore: true,
        isLoadingMore: true,
      ),
    );

    try {
      final next = current.query.isEmpty
          ? await _repository.getArtworks(
              offset: _loadedCount,
              limit: _pageSize,
            )
          : await _repository.searchArtworks(
              current.query,
              offset: _loadedCount,
              limit: _pageSize,
            );
      if (isClosed || state.query != current.query) return;
      _loadedCount += next.length;
      emit(
        ArtworkListLoaded(
          query: current.query,
          items: _merge(current.items, next),
          hasMore: next.length == _pageSize,
        ),
      );
    } on LoadException catch (error) {
      if (isClosed || state.query != current.query) return;
      emit(
        ArtworkListLoaded(
          query: current.query,
          items: current.items,
          hasMore: true,
          loadMoreError: error,
        ),
      );
    }
  }

  Future<void> _load(String query) async {
    _loadedCount = 0;
    emit(ArtworkListLoading(query: query));
    try {
      final items = query.isEmpty
          ? await _repository.getArtworks(offset: 0, limit: _pageSize)
          : await _repository.searchArtworks(
              query,
              offset: 0,
              limit: _pageSize,
            );
      if (isClosed || state.query != query) return;
      _loadedCount = items.length;
      emit(
        ArtworkListLoaded(
          query: query,
          items: items,
          hasMore: items.length == _pageSize,
        ),
      );
    } on LoadException catch (error) {
      if (isClosed || state.query != query) return;
      emit(ArtworkListFailure(query: query, error: error));
    }
  }

  List<ArtworkModel> _merge(
    List<ArtworkModel> current,
    List<ArtworkModel> next,
  ) {
    final seen = {for (final artwork in current) artwork.id};
    return [...current, ...next.where((artwork) => seen.add(artwork.id))];
  }

  @override
  Future<void> close() {
    _searchTimer?.cancel();
    return super.close();
  }
}
