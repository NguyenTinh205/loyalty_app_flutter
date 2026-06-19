import '../../domain/entities/membership_tier.dart';

class MembershipTierModel extends MembershipTier {
  const MembershipTierModel({
    required super.id,
    required super.tierName,
    required super.minPoints,
    required super.pointMultiplier,
    super.benefits,
    super.colorCode,
  });

  factory MembershipTierModel.fromJson(Map<String, dynamic> json) {
    return MembershipTierModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      tierName: json['name']?.toString() ?? '',
      minPoints: int.tryParse(json['min_points']?.toString() ?? '') ?? 0,
      pointMultiplier: double.tryParse(json['point_multiplier']?.toString() ?? '') ?? 1.0,
      benefits: json['benefits']?.toString(),
      colorCode: json['color_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': tierName,
      'min_points': minPoints,
      'point_multiplier': pointMultiplier,
      'benefits': benefits,
      'color_code': colorCode,
    };
  }
}
