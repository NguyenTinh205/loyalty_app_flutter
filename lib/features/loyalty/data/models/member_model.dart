import '../../domain/entities/member.dart';
import 'membership_tier_model.dart';

class MemberProgressModel extends MemberProgress {
  const MemberProgressModel({
    required super.current,
    required super.target,
    required super.percentage,
    required super.nextTierName,
  });

  factory MemberProgressModel.fromJson(Map<String, dynamic> json) {
    return MemberProgressModel(
      current: int.tryParse(json['current']?.toString() ?? '') ?? 0,
      target: int.tryParse(json['target']?.toString() ?? '') ?? 0,
      percentage: double.tryParse(json['percentage']?.toString() ?? '') ?? 0.0,
      nextTierName: json['next_tier_name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current': current,
      'target': target,
      'percentage': percentage,
      'next_tier_name': nextTierName,
    };
  }
}

class MemberModel extends Member {
  const MemberModel({
    required super.id,
    required super.phoneNumber,
    super.fullName,
    super.email,
    super.dateOfBirth,
    required super.currentPoints,
    required super.totalAccumulatedPoints,
    super.tierId,
    super.tier,
    super.barcode,
    super.isActive,
    super.progress,
    super.gender,
    super.refreshToken,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    return MemberModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      phoneNumber: json['phone_number']?.toString() ?? '',
      fullName: json['full_name']?.toString(),
      email: json['email']?.toString(),
      dateOfBirth: (json['date_of_birth'] ?? json['dob']) != null
          ? DateTime.tryParse((json['date_of_birth'] ?? json['dob']).toString())
          : null,
      currentPoints:
          int.tryParse(json['current_points']?.toString() ?? '') ?? 0,
      totalAccumulatedPoints:
          int.tryParse(json['total_accumulated_points']?.toString() ?? '') ??
          int.tryParse(json['current_points']?.toString() ?? '') ??
          0,
      tierId: json['tier_id'] != null
          ? int.tryParse(json['tier_id'].toString())
          : null,
      tier: json['tier'] != null
          ? MembershipTierModel.fromJson(json['tier'])
          : null,
      barcode: json['barcode']?.toString(),
      isActive: json['is_active'] is bool ? json['is_active'] : true,
      progress: json['progress'] != null
          ? MemberProgressModel.fromJson(json['progress'])
          : null,
      gender: json['gender']?.toString(),
      refreshToken: json['refresh_token']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone_number': phoneNumber,
      'full_name': fullName,
      'email': email,
      'dob': dateOfBirth?.toIso8601String(),
      'current_points': currentPoints,
      'total_accumulated_points': totalAccumulatedPoints,
      'tier_id': tierId,
      'tier': (tier as MembershipTierModel?)?.toJson(),
      'is_active': isActive,
      'progress': (progress as MemberProgressModel?)?.toJson(),
      'gender': gender,
      'refresh_token': refreshToken,
    };
  }
}
