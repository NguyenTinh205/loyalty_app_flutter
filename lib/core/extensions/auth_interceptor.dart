import 'package:dio/dio.dart';
import 'package:loyalty_app/core/di/injection.dart';
import 'package:loyalty_app/core/utils/shared_prefs_helper.dart';
import 'package:loyalty_app/features/auth/domain/repositories/auth_repository.dart';

class AuthInterceptor extends Interceptor {
  final SharedPrefsHelper _sharedPrefs;
  final Dio _mainDio;

  AuthInterceptor(this._sharedPrefs, this._mainDio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Lấy access_token đính kèm vào mọi request ngoại trừ các API auth (như login, sendOtp)
    final accessToken = await _sharedPrefs.getAccessToken();
    if (accessToken != null && !options.path.contains('/auth/')) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final requestOptions = err.requestOptions;
      final authRepository = sl<AuthRepository>();

      // 🔥 BẮT BUỘC SỬA 1: Ngăn chặn vòng lặp vô hạn.
      // Nếu chính đường dẫn API refresh token (hoặc endpoint làm mới của bạn) bị 401,
      // nghĩa là cả Access và Refresh Token đều đã chết hẳn. Phải logout ngay lập tức.
      if (requestOptions.path.contains('refresh-token') || requestOptions.path.contains('/auth/')) {
        await authRepository.logout();
        return handler.next(err); // Trả lỗi 401 về để Bloc/UI xử lý đá user ra màn Login
      }
      
      // Tiến hành gọi hàm làm mới token
      final newAccessToken = await authRepository.refreshToken();

      if (newAccessToken != null) {
        // Làm mới thành công -> Cập nhật Header token mới cho request cũ bị lỗi
        requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        
        // Cấu hình options để thực hiện lại (Retry)
        final options = Options(
          method: requestOptions.method,
          headers: requestOptions.headers,
        );

        try {
          // Thực hiện gọi lại request cũ với dữ liệu mới bằng mainDio ban đầu
          final response = await _mainDio.request(
            requestOptions.path,
            options: options,
            data: requestOptions.data,
            queryParameters: requestOptions.queryParameters,
          );
          return handler.resolve(response); // Trả kết quả thành công về cho tầng Repository/DataSource
        } on DioException catch (retryErr) {
          return handler.next(retryErr);
        }
      } else {
        // 🔥 BẮT BUỘC SỬA 2: Khi refreshToken() trả về null (Thất bại hoàn toàn)
        await authRepository.logout();
        
        // Trả về lỗi ban đầu để Bloc nhận diện trạng thái Unauthenticated và chuyển hướng màn hình
        return handler.next(err); 
      }
    }
    
    return handler.next(err); // Tiếp tục trả các lỗi khác (400, 500...) đi tiếp
  }
}