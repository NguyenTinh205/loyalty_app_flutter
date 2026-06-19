class VerifyOtpResult {
  final bool isRegistered;
  final String? registrationToken;
  final String? accessToken;
  final String? refreshToken;

  VerifyOtpResult({
    required this.isRegistered,
    this.registrationToken,
    this.accessToken,
    this.refreshToken,
  });
}
