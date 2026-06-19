import 'package:dio/dio.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/controller/auth_bloc.dart';
import '../di/injection.dart';
import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorage tokenStorage;
  final AuthRepository authRepository;
  final Dio dio;

  AuthInterceptor(this.tokenStorage, this.authRepository, this.dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Nếu request chưa khai báo sẵn Authorization header, ta mới tự động gán token mặc định
    if (!options.headers.containsKey('Authorization')) {
      final token = await tokenStorage.getAccessToken();
      if (token != null && !options.path.contains('/auth/')) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    return handler.next(options);
  }


  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final requestOptions = err.requestOptions;

      // Tránh tự động refresh token và tạo vòng lặp vô hạn đối với các API Auth/Logout
      if (requestOptions.path.contains('logout') ||
          requestOptions.path.contains('refresh-token') ||
          requestOptions.path.contains('send-otp') ||
          requestOptions.path.contains('verify-otp') ||
          requestOptions.path.contains('register')) {
        
        // Chỉ kích hoạt SessionExpired nếu lỗi 401 xảy ra khi đang cố gắng refresh-token.
        // Đối với register, verify-otp, send-otp, logout khi lỗi 401 ta để UI tự xử lý thông tin lỗi.
        if (requestOptions.path.contains('refresh-token')) {
          sl<AuthBloc>().add(SessionExpired());
        }
        return handler.next(err);
      }

      try {
        final newToken = await authRepository.refreshToken();
        if (newToken != null) {
          requestOptions.headers['Authorization'] = 'Bearer $newToken';
          final response = await dio.fetch(requestOptions);
          return handler.resolve(response);
        }
      } catch (e) {
        sl<AuthBloc>().add(SessionExpired());
        return handler.next(err);
      }
    }
    return handler.next(err);
  }
}