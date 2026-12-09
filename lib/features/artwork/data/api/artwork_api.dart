import 'package:dio/dio.dart';
import 'package:chicago_art_catalog/features/artwork/data/dto/artwork_response_dto.dart';

final class ArtworkApi {
  const ArtworkApi(this._dio);

  final Dio _dio;

  static const String _fields =
      'id,title,artist_display,artist_id,'
      'artist_title,date_display,medium_display,image_id,'
      'classification_title,department_title';

  Future<ArtworkSearchResponseDto> search({
    String? query,
    required int offset,
    required int limit,
  }) async {
    final page = offset ~/ limit + 1;
    final response = await _dio.get<Map<String, dynamic>>(
      '/artworks/search',
      queryParameters: {
        'fields': _fields,
        'limit': limit,
        'page': page,
        ..._searchQuery(query),
      },
    );
    return _toSearchResponse(response.data);
  }

  Future<ArtworkSearchResponseDto> getByArtist(
    int artistId, {
    required int limit,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/artworks/search',
      queryParameters: {
        'query[term][artist_id]': artistId,
        'fields': _fields,
        'limit': limit,
        'page': 1,
      },
    );
    return _toSearchResponse(response.data);
  }

  Future<ArtworkResponseDto> getArtwork(int id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/artworks/$id',
      queryParameters: {'fields': _fields},
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty response');
    }
    return ArtworkResponseDto.fromJson(data);
  }

  ArtworkSearchResponseDto _toSearchResponse(Map<String, dynamic>? data) {
    if (data == null) {
      throw const FormatException('Empty response');
    }
    return ArtworkSearchResponseDto.fromJson(data);
  }

  /// Elasticsearch-запрос в bracket-нотации: сервер принимает его только в GET,
  /// поэтому полнотекстовый поиск и фильтр «есть картинка» собираются здесь.
  Map<String, dynamic> _searchQuery(String? query) {
    final trimmed = query?.trim() ?? '';
    if (trimmed.isEmpty) {
      return {'query[exists][field]': 'image_id'};
    }
    return {
      'query[bool][must][0][multi_match][query]': trimmed,
      'query[bool][must][0][multi_match][fields][0]': 'title',
      'query[bool][must][0][multi_match][fields][1]': 'artist_title',
      'query[bool][must][1][exists][field]': 'image_id',
    };
  }
}
