import 'package:dio/dio.dart';

import '../models/pokemon.dart';
import '../models/pokemon_detail.dart';
import '../services/pokeapi_dio_client.dart';
import 'pokemon_cache.dart';

class PokemonRepository {
  final Dio _dio;
  final PokemonCache _cache;

  PokemonRepository({required Dio dio, required PokemonCache cache})
    : _dio = dio,
      _cache = cache;

  factory PokemonRepository.create() {
    final client = PokeApiDioClient();
    return PokemonRepository(dio: client.dio, cache: PokemonCache());
  }

  Future<List<Pokemon>> fetchPokemonPage({
    required int limit,
    required int offset,
  }) async {
    try {
      final res = await _dio.get(
        '/pokemon',
        queryParameters: {'limit': limit, 'offset': offset},
      );

      final results = (res.data['results'] as List<dynamic>);
      return results
          .map((e) => Pokemon.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw Exception(_dioErrorMessage(e));
    }
  }

  Future<PokemonDetail> fetchPokemonDetail(int id) async {
    final cached = _cache.getDetail(id);
    if (cached != null) return cached;

    try {
      final res = await _dio.get('/pokemon/$id');
      final detail = PokemonDetail.fromJson(
        Map<String, dynamic>.from(res.data),
      );
      _cache.putDetail(detail);
      return detail;
    } on DioException catch (e) {
      throw Exception(_dioErrorMessage(e));
    }
  }

  String _dioErrorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Timeout. Please try again.';
      case DioExceptionType.connectionError:
        return 'Connection error. Check your internet.';
      case DioExceptionType.badResponse:
        return 'Bad response: ${e.response?.statusCode}';
      default:
        return 'Request failed: ${e.message}';
    }
  }
}
