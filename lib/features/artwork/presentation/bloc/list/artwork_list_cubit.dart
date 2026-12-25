import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_page_model.dart';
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
        fromCache: current.fromCache,
        isLoadingMore: true,
      ),
    );

    try {
      final ArtworkPageModel next;
      if (current.query.isEmpty) {
        next = await _repository.getArtworks(
          offset: _loadedCount,
          limit: _pageSize,
        );
      } else {
        final found = await _repository.searchArtworks(
          current.query,
          offset: _loadedCount,
          limit: _pageSize,
        );
        next = ArtworkPageModel(items: found);
      }
      if (isClosed || state.query != current.query) return;
      _loadedCount += next.items.length;
      emit(
        ArtworkListLoaded(
          query: current.query,
          items: _merge(current.items, next.items),
          hasMore: next.items.length == _pageSize,
          fromCache: current.fromCache || next.fromCache,
        ),
      );
    } on LoadException catch (error) {
      if (isClosed || state.query != current.query) return;
      emit(
        ArtworkListLoaded(
          query: current.query,
          items: current.items,
          hasMore: true,
          fromCache: current.fromCache,
          loadMoreError: error,
        ),
      );
    }
  }

  Future<void> _load(String query) async {
    _loadedCount = 0;
    emit(ArtworkListLoading(query: query));
    try {
      final ArtworkPageModel page;
      if (query.isEmpty) {
        page = await _repository.getArtworks(offset: 0, limit: _pageSize);
      } else {
        final found = await _repository.searchArtworks(
          query,
          offset: 0,
          limit: _pageSize,
        );
        page = ArtworkPageModel(items: found);
      }
      if (isClosed || state.query != query) return;
      _loadedCount = page.items.length;
      emit(
        ArtworkListLoaded(
          query: query,
          items: page.items,
          hasMore: page.items.length == _pageSize,
          fromCache: page.fromCache,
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
