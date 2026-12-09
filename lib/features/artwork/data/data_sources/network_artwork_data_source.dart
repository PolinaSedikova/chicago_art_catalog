import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/features/artwork/data/api/artwork_api.dart';
import 'package:chicago_art_catalog/features/artwork/data/data_sources/i_artwork_data_source.dart';
import 'package:chicago_art_catalog/features/artwork/data/dto/artwork_response_dto.dart';

final class NetworkArtworkDataSource implements IArtworkDataSource {
  const NetworkArtworkDataSource(this._api);

  final ArtworkApi _api;

  @override
  Future<ArtworkSearchResponseDto> search({
    String? query,
    required int offset,
    required int limit,
  }) => _guard(() => _api.search(query: query, offset: offset, limit: limit));

  @override
  Future<ArtworkSearchResponseDto> getByArtist(
    int artistId, {
    required int limit,
  }) => _guard(() => _api.getByArtist(artistId, limit: limit));

  @override
  Future<ArtworkResponseDto> getArtwork(int id) =>
      _guard(() => _api.getArtwork(id));

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw _fromDio(error);
    } on CheckedFromJsonException {
      throw const BadResponseException();
    } on FormatException {
      throw const BadResponseException();
    }
  }

  LoadException _fromDio(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => const TimeoutLoadException(),
    DioExceptionType.badResponse when error.response?.statusCode == 404 =>
      const NotFoundException(),
    DioExceptionType.badResponse => ServerException(error.response?.statusCode),
    DioExceptionType.unknown when error.error is FormatException =>
      const BadResponseException(),
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate ||
    DioExceptionType.cancel ||
    DioExceptionType.unknown => const NoConnectionException(),
  };
}
