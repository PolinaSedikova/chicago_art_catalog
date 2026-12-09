final class ArtworkModel {
  const ArtworkModel({
    required this.id,
    required this.title,
    this.artistDisplay,
    this.dateDisplay,
    this.mediumDisplay,
    this.imageId,
    this.artistId,
    this.classificationTitle,
    this.departmentTitle,
    this.relatedIds = const [],
  });

  final int id;
  final String title;
  final String? artistDisplay;
  final String? dateDisplay;
  final String? mediumDisplay;
  final String? imageId;
  final int? artistId;
  final String? classificationTitle;
  final String? departmentTitle;
  final List<int> relatedIds;
}
