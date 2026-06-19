import 'package:equatable/equatable.dart';
import 'membership_tier.dart';

class MemberProgress extends Equatable {
  final int current;
  final int target;
  final double percentage;
  final String nextTierName;

  const MemberProgress({
    required this.current,
    required this.target,
    required this.percentage,
    required this.nextTierName,
  });

  @override
  List<Object?> get props => [current, target, percentage, nextTierName];
}

class Member extends Equatable {
  final int id;
  final String phoneNumber;
  final String? fullName;
  final String? email;
  final DateTime? dateOfBirth;
  final int currentPoints;
  final int totalAccumulatedPoints;
  final int? tierId;
  final MembershipTier? tier;
  final String? barcode;
  final bool isActive;
  final MemberProgress? progress;
  final String? gender;
  final String? refreshToken;

  const Member({
    required this.id,
    required this.phoneNumber,
    this.fullName,
    this.email,
    this.dateOfBirth,
    required this.currentPoints,
    required this.totalAccumulatedPoints,
    this.tierId,
    this.tier,
    this.barcode,
    this.isActive = true,
    this.progress,
    this.gender,
    this.refreshToken,
  });

  @override
  List<Object?> get props => [
        id,
        phoneNumber,
        fullName,
        email,
        dateOfBirth,
        currentPoints,
        totalAccumulatedPoints,
        tierId,
        tier,
        barcode,
        isActive,
        progress,
        gender,
        refreshToken,
      ];
}
