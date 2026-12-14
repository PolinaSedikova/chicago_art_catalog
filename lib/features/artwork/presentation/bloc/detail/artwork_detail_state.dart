import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';

sealed class ArtworkDetailState {
  const ArtworkDetailState();
}

final class ArtworkDetailLoading extends ArtworkDetailState {
  const ArtworkDetailLoading();
}

final class ArtworkDetailLoaded extends ArtworkDetailState {
  const ArtworkDetailLoaded(this.artwork, {this.related = const []});

  final ArtworkModel artwork;
  final List<ArtworkModel> related;
}

final class ArtworkDetailNotFound extends ArtworkDetailState {
  const ArtworkDetailNotFound(this.id);

  final int id;
}

final class ArtworkDetailFailure extends ArtworkDetailState {
  const ArtworkDetailFailure(this.id, this.error);

  final int id;
  final LoadException error;
}
