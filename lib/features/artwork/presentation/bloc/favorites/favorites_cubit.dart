import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/platform/export_result.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_favorites_repository.dart';

/// Избранное в корне приложения: звезда на детали и раздел «Избранное»
/// работают с одним и тем же состоянием.
class FavoritesCubit extends Cubit<List<ArtworkModel>> {
  FavoritesCubit(this._repository) : super(const []);

  final IFavoritesRepository _repository;

  Future<void>? _loadFuture;
  Future<void> _pending = Future<void>.value();

  Future<void> load() => _loadFuture ??= _load();

  Future<void> _load() async {
    final items = await _repository.getAll();
    if (isClosed) return;
    emit(List<ArtworkModel>.unmodifiable(items));
  }

  bool contains(int id) => state.any((item) => item.id == id);

  /// Операции идут последовательно: быстрые нажатия и нажатие до окончания
  /// загрузки не приводят к потере списка.
  Future<void> toggle(ArtworkModel artwork) {
    final operation = _pending.then((_) => _toggle(artwork));

    _pending = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return operation;
  }

  Future<void> _toggle(ArtworkModel artwork) async {
    await load();
    if (isClosed) return;

    final next = contains(artwork.id)
        ? [
            for (final item in state)
              if (item.id != artwork.id) item,
          ]
        : [...state, artwork];

    await _repository.saveAll(next);
    if (isClosed) return;

    emit(List<ArtworkModel>.unmodifiable(next));
  }

  Future<ExportResult> export() async {
    try {
      await load();
      await _pending;
      return await _repository.export(state);
    } on Object catch (error) {
      return ExportFailed(error.toString());
    }
  }
}
