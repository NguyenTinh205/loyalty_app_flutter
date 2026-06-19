import 'package:dio/dio.dart';
import '../../../../core/services/notification_service.dart';
import '../models/auth_response_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> sendOtp(String phone);
  Future<AuthResponseModel> verifyOtp(String phone, String code);
  Future<AuthResponseModel> completeRegistration({
    required String fullName,
    required String email,
    required String dob,
    required String registrationToken,
  });
  Future<void> registerDevice();
  Future<AuthResponseModel> logout({String? refreshToken});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<AuthResponseModel> sendOtp(String phone) async {
    final response = await dio.post(
      '/api/member/send-otp',
      data: {'phone': phone},
    );
    return AuthResponseModel.fromJson(response.data);
  }

  @override
  Future<AuthResponseModel> verifyOtp(String phone, String code) async {
    final response = await dio.post(
      '/api/member/verify-otp',
      data: {'phone': phone, 'code': code},
    );
    return AuthResponseModel.fromJson(response.data);
  }

  @override
  Future<AuthResponseModel> completeRegistration({
    required String fullName,
    required String email,
    required String dob,
    required String registrationToken,
  }) async {
    final response = await dio.post(
      '/api/member/complete-registration',
      data: {'full_name': fullName, 'email': email, 'date_of_birth': dob},
      options: Options(headers: {'Authorization': 'Bearer $registrationToken'}),
    );
    return AuthResponseModel.fromJson(response.data);
  }

  @override
  Future<void> registerDevice() async {
    try {
      final deviceInfoMap = await NotificationService()
          .getDeviceAndNotificationInfo();
      final fcmToken = deviceInfoMap['fcmToken'] ?? '';

      final deviceInfo = {
        'device_id': deviceInfoMap['deviceId'] ?? '',
        'platform': deviceInfoMap['platform'] ?? '',
        'device_name': deviceInfoMap['deviceName'] ?? '',
        'os_version': deviceInfoMap['osVersion'] ?? '',
        'app_version': deviceInfoMap['appVersion'] ?? '',
        'language': deviceInfoMap['language'] ?? '',
      };

      await dio.post(
        '/api/member/register',
        data: {'fcm_token': fcmToken, 'device_info': deviceInfo},
      );
      print(
        'Đăng ký thiết bị (FCM Token & Device Info) lên Backend thành công!',
      );
    } catch (e) {
      print('Lỗi đăng ký thiết bị lên Backend: $e');
    }
  }

  @override
  Future<AuthResponseModel> logout({String? refreshToken}) async {
    print('Calling logout API with refreshToken: $refreshToken');
    final response = await dio.post(
      '/api/member/logout',
      data: refreshToken != null ? {'refresh_token': refreshToken} : null,
    );
    return AuthResponseModel.fromJson(response.data);
  }
}
