import 'package:equatable/equatable.dart';

class RedeemResult extends Equatable {
  final int memberVoucherId;
  final String voucherCode;
  final DateTime? expiryDate;
  final int remainingPoints;

  const RedeemResult({
    required this.memberVoucherId,
    required this.voucherCode,
    this.expiryDate,
    required this.remainingPoints,
  });

  @override
  List<Object?> get props => [memberVoucherId, voucherCode, expiryDate, remainingPoints];
}
