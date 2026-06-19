import '../../../loyalty/domain/entities/member.dart';

class AuthResponseModel {
  final bool success;
  final String message;
  final AuthDataModel? data;

  AuthResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? AuthDataModel.fromJson(json['data']) : null,
    );
  }
}

class AuthDataModel {
  final String? accessToken;
  final String? refreshToken;
  final String? registrationToken;
  final MemberModel? member;

  AuthDataModel({
    this.accessToken,
    this.refreshToken,
    this.registrationToken,
    this.member,
  });

  factory AuthDataModel.fromJson(Map<String, dynamic> json) {
    return AuthDataModel(
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
      registrationToken: json['registration_token'],
      member: json['member'] != null ? MemberModel.fromJson(json['member']) : null,
    );
  }
}

class MemberModel extends Member {
  const MemberModel({
    required super.id,
    required super.phoneNumber,
    super.fullName,
    super.email,
    super.currentPoints = 0,
    super.totalAccumulatedPoints = 0,
    super.refreshToken,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    int parsedId = 0;
    if (json['id'] != null) {
      parsedId = json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0;
    }

    return MemberModel(
      id: parsedId,
      phoneNumber: json['phone_number'],
      fullName: json['full_name'],
      email: json['email'],
      currentPoints: json['current_points'] ?? 0,
      totalAccumulatedPoints: json['total_accumulated_points'] ?? 0,
      refreshToken: json['refresh_token'],
    );
  }
}
