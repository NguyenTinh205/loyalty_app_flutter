import '../../domain/entities/member_voucher.dart';
import 'voucher_model.dart';

class MemberVoucherModel extends MemberVoucher {
  const MemberVoucherModel({
    required super.id,
    required super.code,
    required super.status,
    super.expiryDate,
    super.usedAt,
    super.voucher,
  });

  factory MemberVoucherModel.fromJson(Map<String, dynamic> json) {
    return MemberVoucherModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      code: json['code']?.toString() ?? json['voucher_code']?.toString() ?? '',
      status: json['status']?.toString() ?? 'AVAILABLE',
      expiryDate: json['expiry_date'] != null ? DateTime.tryParse(json['expiry_date'].toString()) : null,
      usedAt: json['used_at'] != null ? DateTime.tryParse(json['used_at'].toString()) : null,
      voucher: json['voucher'] != null ? VoucherModel.fromJson(json['voucher']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'status': status,
      'expiry_date': expiryDate?.toIso8601String(),
      'used_at': usedAt?.toIso8601String(),
      'voucher': (voucher as VoucherModel?)?.toJson(),
    };
  }
}
