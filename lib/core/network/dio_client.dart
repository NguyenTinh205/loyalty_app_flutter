import 'package:dio/dio.dart';
import 'auth_interceptor.dart';
import '../storage/token_storage.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';

import 'alice_provider.dart';

class DioClient {
  late final Dio dio;

  DioClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://nonoily-overinfluential-deegan.ngrok-free.dev',
        //https://api-datn-3a5s.onrender.com
        //https://nonoily-overinfluential-deegan.ngrok-free.dev
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        contentType: 'application/json',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ),
    );
    
    dio.interceptors.add(alice.getDioInterceptor());
    
    dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));
  }

  void addAuthInterceptor(TokenStorage tokenStorage, AuthRepository authRepo) {
    dio.interceptors.add(AuthInterceptor(tokenStorage, authRepo, dio));
  }
}
