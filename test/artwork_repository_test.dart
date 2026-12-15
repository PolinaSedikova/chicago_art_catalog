import 'package:flutter_test/flutter_test.dart';
import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/data/artwork_repository.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/i_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/i_local_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/dto/artwork_dto.dart';
import 'package:chicago_art_catalog/features/artwork/data/dto/artwork_response_dto.dart';
import 'package:chicago_art_catalog/features/artwork/data/dto/stored_artwork_dto.dart';
import 'package:chicago_art_catalog/features/artwork/data/favorites_repository.dart';
import 'package:chicago_art_catalog/features/artwork/data/mappers/stored_artwork_mapper.dart';
import 'package:chicago_art_catalog/features/artwork/domain/artwork_model.dart';

const _seurat = ArtworkModel(
  id: 27992,
  title: 'A Sunday on La Grande Jatte',
  artistDisplay: 'Georges Seurat',
  artistId: 40810,
);

const _seuratStudy = ArtworkModel(
  id: 61616,
  title: 'Oil Sketch for La Grande Jatte',
  artistDisplay: 'Georges Seurat',
  artistId: 40810,
);

final class _FakeNetwork implements IArtworkDataSource {
  _FakeNetwork({this.error, this.artwork, this.artistWorks = const []});

  final LoadException? error;
  final ArtworkDto? artwork;
  final List<ArtworkDto> artistWorks;

  @override
  Future<ArtworkSearchResponseDto> search({
    String? query,
    required int offset,
    required int limit,
  }) async {
    if (error case final error?) throw error;
    return const ArtworkSearchResponseDto();
  }

  @override
  Future<ArtworkSearchResponseDto> getByArtist(
    int artistId, {
    required int limit,
  }) async {
    if (error case final error?) throw error;
    return ArtworkSearchResponseDto(data: artistWorks);
  }

  @override
  Future<ArtworkResponseDto> getArtwork(int id) async {
    if (error case final error?) throw error;
    return ArtworkResponseDto(data: artwork);
  }
}

final class _FakeLocal implements ILocalArtworkDataSource {
  final Map<String, List<StoredArtworkDto>> pages = {};
  final Map<int, StoredArtworkDto> entries = {};
  final List<StoredArtworkDto> favorites = [];

  @override
  Future<List<StoredArtworkDto>?> getPage({
    required int offset,
    required int limit,
  }) async => pages['page_${offset}_$limit'];

  @override
  Future<void> savePage({
    required int offset,
    required int limit,
    required List<StoredArtworkDto> items,
  }) async {
    pages['page_${offset}_$limit'] = items;
  }

  @override
  Future<StoredArtworkDto?> getArtwork(int id) async => entries[id];

  @override
  Future<void> saveArtwork(StoredArtworkDto item) async {
    entries[item.id] = item;
  }

  @override
  Future<List<StoredArtworkDto>> getFavorites() async => favorites;

  @override
  Future<void> saveFavorites(List<StoredArtworkDto> items) async {
    favorites
      ..clear()
      ..addAll(items);
  }
}

void main() {
  test('без сети отдаёт сохранённую страницу с плашкой', () async {
    final local = _FakeLocal()
      ..pages['page_0_10'] = [_seurat.toStored(), _seuratStudy.toStored()];
    final repository = ArtworkRepository(
      _FakeNetwork(error: const NoConnectionException()),
      local,
    );

    final page = await repository.getArtworks(offset: 0, limit: 10);

    expect(page.fromCache, isTrue);
    expect(page.items.map((item) => item.id), [_seurat.id, _seuratStudy.id]);
  });

  test('без сети и без сохранённого пробрасывает ошибку', () async {
    final repository = ArtworkRepository(
      _FakeNetwork(error: const NoConnectionException()),
      _FakeLocal(),
    );

    await expectLater(
      repository.getArtworks(offset: 0, limit: 10),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('ошибка сервера не подменяется сохранённой страницей', () async {
    final local = _FakeLocal()..pages['page_0_10'] = [_seurat.toStored()];
    final repository = ArtworkRepository(
      _FakeNetwork(error: const ServerException(500)),
      local,
    );

    await expectLater(
      repository.getArtworks(offset: 0, limit: 10),
      throwsA(isA<ServerException>()),
    );
  });

  test('успешная деталь сохраняется вместе со связанными работами', () async {
    final local = _FakeLocal();
    final repository = ArtworkRepository(
      _FakeNetwork(
        artwork: const ArtworkDto(id: 27992, title: 'A Sunday', artistId: 7),
        artistWorks: const [
          ArtworkDto(id: 61616, title: 'Oil Sketch'),
          ArtworkDto(id: 27992, title: 'A Sunday'),
        ],
      ),
      local,
    );

    final details = await repository.getArtworkDetails(27992);

    expect(details.related.map((item) => item.id), [61616]);
    expect(local.entries[27992]?.relatedIds, [61616]);
    expect(local.entries[61616]?.title, 'Oil Sketch');
  });

  test('без сети открывает сохранённую деталь и связанные работы', () async {
    final local = _FakeLocal()
      ..entries[27992] = _seurat.toStored(relatedIds: [_seuratStudy.id])
      ..entries[61616] = _seuratStudy.toStored();
    final repository = ArtworkRepository(
      _FakeNetwork(error: const NoConnectionException()),
      local,
    );

    final details = await repository.getArtworkDetails(27992);

    expect(details.artwork.title, _seurat.title);
    expect(details.related.single.id, _seuratStudy.id);
  });

  test('CSV избранного держит одну запись на строке', () {
    final csv = buildFavoritesCsv(const [
      ArtworkModel(
        id: 1,
        title: 'Title, "quoted"',
        artistDisplay: 'Alma Thomas\nAmerican, 1891-1978',
      ),
    ]);

    final lines = csv.trimRight().split('\n');

    expect(
      lines.first,
      'id,title,artist,date,medium,classification,department',
    );
    expect(lines.length, 2);
    expect(
      lines.last,
      '1,"Title, ""quoted""","Alma Thomas, American, 1891-1978",,,,',
    );
  });
}
