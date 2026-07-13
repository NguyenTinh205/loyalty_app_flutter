import 'package:dio/dio.dart';
import '../../../../core/utils/shared_prefs_helper.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/verify_otp_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SharedPrefsHelper sharedPrefs;
  final TokenStorage tokenStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.sharedPrefs,
    required this.tokenStorage,
  });

  @override
  Future<void> sendOtp(String phone) async {
    final response = await remoteDataSource.sendOtp(phone);
    if (!response.success) {
      throw Exception(response.message);
    }
  }

  @override
  Future<VerifyOtpResult> verifyOtp(String phone, String code) async {
    final response = await remoteDataSource.verifyOtp(phone, code);
    if (!response.success) {
      throw Exception(response.message);
    }

    final data = response.data;
    if (data == null) throw Exception('Data null from server');

    if (data.accessToken != null) {
      print("ACCESS_TOKEN KHÁCH HÀNG (VERIFY OTP ĐĂNG NHẬP THÀNH CÔNG): ${data.accessToken}");
      await tokenStorage.saveTokens(
        access: data.accessToken!,
        refresh: data.refreshToken ?? '',
      );
      return VerifyOtpResult(
        isRegistered: true,
        accessToken: data.accessToken,
        refreshToken: data.refreshToken,
      );
    } else {
      return VerifyOtpResult(
        isRegistered: false,
        registrationToken: data.registrationToken,
      );
    }
  }

  @override
  Future<void> completeRegistration({
    required String fullName,
    required String email,
    required String dob,
    required String registrationToken,
  }) async {
    final response = await remoteDataSource.completeRegistration(
      fullName: fullName,
      email: email,
      dob: dob,
      registrationToken: registrationToken,
    );

    if (!response.success) {
      throw Exception(response.message);
    }

    if (response.data?.accessToken != null) {
      print("ACCESS_TOKEN KHÁCH HÀNG (ĐĂNG KÝ MỚI THÀNH CÔNG): ${response.data!.accessToken}");
      await tokenStorage.saveTokens(
        access: response.data!.accessToken!,
        refresh: response.data!.refreshToken ?? '',
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      final rToken = await tokenStorage.getRefreshToken();
      await remoteDataSource.logout(refreshToken: rToken);
    } catch (_) {
    }
    await sharedPrefs.clear();
    await tokenStorage.clearTokens();
  }

  @override
  Future<String?> refreshToken() async {
    final currentRefreshToken = await tokenStorage.getRefreshToken();
    if (currentRefreshToken == null || currentRefreshToken.isEmpty) {
      throw Exception('No refresh token available');
    }

    final cleanDio = Dio(BaseOptions(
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
    ));

    try {
      final response = await cleanDio.post(
        '/api/member/refresh-token',
        data: {'refresh_token': currentRefreshToken},
      );
      
      final newAccessToken = response.data['data']['access_token'];
      final newRefreshToken = response.data['data']['refresh_token'];
      
      if (newAccessToken != null) {
        await tokenStorage.saveTokens(
          access: newAccessToken,
          refresh: newRefreshToken ?? currentRefreshToken,
        );
        return newAccessToken;
      }
      throw Exception('Failed to refresh token');
    } catch (e) {
      await logout();
      rethrow;
    }
  }

  @override
  Future<void> registerDevice() async {
    await remoteDataSource.registerDevice();
  }
}
