import '../../domain/entities/voucher.dart';

class VoucherModel extends Voucher {
  const VoucherModel({
    required super.id,
    required super.code,
    required super.title,
    super.description,
    required super.pointCost,
    required super.discountType,
    required super.discountValue,
    super.maxDiscount,
    super.minOrderValue = 0,
    super.stockQuantity = 0,
    super.applicableTiers,
    super.validFrom,
    super.validTo,
    super.isActive = true,
    super.isTierEligible,
    super.hasEnoughPoints,
    super.canRedeem,
    super.pointsNeededToRedeem,
    super.requiredTier,
  });

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    DiscountType type = DiscountType.fixed;
    if (json['discount_type']?.toString().toUpperCase() == 'PERCENT') {
      type = DiscountType.percent;
    }
    
    return VoucherModel(
      id: int.tryParse(json['id']?.toString() ?? json['voucher_id']?.toString() ?? json['voucherId']?.toString() ?? '') ?? 0,
      code: json['code']?.toString() ?? json['voucher_code']?.toString() ?? json['voucherCode']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      pointCost: int.tryParse(json['point_cost']?.toString() ?? '') ?? 0,
      discountType: type,
      discountValue: double.tryParse(json['discount_value']?.toString() ?? '') ?? 0.0,
      maxDiscount: json['max_discount'] != null ? double.tryParse(json['max_discount'].toString()) : null,
      minOrderValue: double.tryParse(json['min_order_value']?.toString() ?? '') ?? 0.0,
      stockQuantity: int.tryParse(json['stock_quantity']?.toString() ?? '') ?? 0,
      applicableTiers: json['applicable_tiers'] != null 
          ? (json['applicable_tiers'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList()
          : null,
      validFrom: json['valid_from'] != null ? DateTime.tryParse(json['valid_from'].toString()) : null,
      validTo: json['valid_to'] != null ? DateTime.tryParse(json['valid_to'].toString()) : null,
      isActive: json['is_active'] is bool ? json['is_active'] : true,
      isTierEligible: json['is_tier_eligible'] is bool ? json['is_tier_eligible'] : null,
      hasEnoughPoints: json['has_enough_points'] is bool ? json['has_enough_points'] : null,
      canRedeem: json['can_redeem'] is bool ? json['can_redeem'] : null,
      pointsNeededToRedeem: json['points_needed_to_redeem'] != null ? int.tryParse(json['points_needed_to_redeem'].toString()) : null,
      requiredTier: json['required_tier'] is Map<String, dynamic> ? json['required_tier'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'description': description,
      'point_cost': pointCost,
      'discount_type': discountType == DiscountType.percent ? 'PERCENT' : 'FIXED',
      'discount_value': discountValue,
      'max_discount': maxDiscount,
      'min_order_value': minOrderValue,
      'stock_quantity': stockQuantity,
      'applicable_tiers': applicableTiers,
      'valid_from': validFrom?.toIso8601String(),
      'valid_to': validTo?.toIso8601String(),
      'is_active': isActive,
      'is_tier_eligible': isTierEligible,
      'has_enough_points': hasEnoughPoints,
      'can_redeem': canRedeem,
      'points_needed_to_redeem': pointsNeededToRedeem,
      'required_tier': requiredTier,
    };
  }
}
