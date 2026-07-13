import 'package:equatable/equatable.dart';
import 'voucher.dart';

class MemberVoucher extends Equatable {
  final int id;
  final String code;
  final String status;
  final DateTime? expiryDate;
  final DateTime? usedAt;
  final Voucher? voucher;

  const MemberVoucher({
    required this.id,
    required this.code,
    required this.status,
    this.expiryDate,
    this.usedAt,
    this.voucher,
  });

  @override
  List<Object?> get props => [id, code, status, expiryDate, usedAt, voucher];
}
