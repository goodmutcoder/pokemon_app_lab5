import 'package:dio/dio.dart';

class PokeApiDioClient {
  final Dio dio;

  PokeApiDioClient._(this.dio);

  factory PokeApiDioClient() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://pokeapi.co/api/v2',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // ignore: avoid_print
          print('🌐 ${options.method} ${options.uri}');
          handler.next(options);
        },
        onError: (e, handler) {
          // ignore: avoid_print
          print('❌ Dio error: ${e.type} ${e.message}');
          handler.next(e);
        },
      ),
    );

    return PokeApiDioClient._(dio);
  }
}
