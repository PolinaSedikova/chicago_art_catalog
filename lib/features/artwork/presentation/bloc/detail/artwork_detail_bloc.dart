import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/domain/i_artwork_repository.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/detail/artwork_detail_event.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/bloc/detail/artwork_detail_state.dart';

class ArtworkDetailBloc extends Bloc<ArtworkDetailEvent, ArtworkDetailState> {
  ArtworkDetailBloc(this._repository) : super(const ArtworkDetailLoading()) {
    on<ArtworkDetailOpened>(_onLoadRequested);
    on<ArtworkDetailRetried>(_onLoadRequested);
  }

  final IArtworkRepository _repository;

  Future<void> _onLoadRequested(
    ArtworkDetailEvent event,
    Emitter<ArtworkDetailState> emit,
  ) async {
    emit(const ArtworkDetailLoading());
    try {
      final details = await _repository.getArtworkDetails(event.id);
      if (isClosed) return;

      emit(ArtworkDetailLoaded(details.artwork, related: details.related));
    } on NotFoundException {
      if (isClosed) return;
      emit(ArtworkDetailNotFound(event.id));
    } on LoadException catch (error) {
      if (isClosed) return;
      emit(ArtworkDetailFailure(event.id, error));
    }
  }
}
