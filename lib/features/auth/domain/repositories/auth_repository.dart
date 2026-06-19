import '../entities/verify_otp_result.dart';

abstract class AuthRepository {
  Future<void> sendOtp(String phone);

  Future<VerifyOtpResult> verifyOtp(String phone, String code);
  
  Future<void> completeRegistration({
    required String fullName,
    required String email,
    required String dob,
    required String registrationToken,
  });
  
  Future<String?> refreshToken();
  
  Future<void> registerDevice();

  Future<void> logout();
}