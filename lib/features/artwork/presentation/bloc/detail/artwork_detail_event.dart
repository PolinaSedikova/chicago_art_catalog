sealed class ArtworkDetailEvent {
  const ArtworkDetailEvent(this.id);

  final int id;
}

final class ArtworkDetailOpened extends ArtworkDetailEvent {
  const ArtworkDetailOpened(super.id);
}

final class ArtworkDetailRetried extends ArtworkDetailEvent {
  const ArtworkDetailRetried(super.id);
}
