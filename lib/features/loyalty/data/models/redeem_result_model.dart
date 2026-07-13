import '../../domain/entities/redeem_result.dart';

class RedeemResultModel extends RedeemResult {
  const RedeemResultModel({
    required super.memberVoucherId,
    required super.voucherCode,
    super.expiryDate,
    required super.remainingPoints,
  });

  factory RedeemResultModel.fromJson(Map<String, dynamic> json) {
    return RedeemResultModel(
      memberVoucherId: int.tryParse(json['member_voucher_id']?.toString() ?? '') ?? 0,
      voucherCode: json['voucher_code']?.toString() ?? '',
      expiryDate: json['expiry_date'] != null ? DateTime.tryParse(json['expiry_date'].toString()) : null,
      remainingPoints: int.tryParse(json['remaining_points']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'member_voucher_id': memberVoucherId,
      'voucher_code': voucherCode,
      'expiry_date': expiryDate?.toIso8601String(),
      'remaining_points': remainingPoints,
    };
  }
}
