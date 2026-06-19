import 'package:equatable/equatable.dart';

enum DiscountType { percent, fixed }

class Voucher extends Equatable {
  final int id;
  final String code;
  final String title;
  final String? description;
  final int pointCost;
  final DiscountType discountType;
  final double discountValue;
  final double? maxDiscount;
  final double minOrderValue;
  final int stockQuantity;
  final List<String>? applicableTiers;
  final DateTime? validFrom;
  final DateTime? validTo;
  final bool isActive;

  const Voucher({
    required this.id,
    required this.code,
    required this.title,
    this.description,
    required this.pointCost,
    required this.discountType,
    required this.discountValue,
    this.maxDiscount,
    this.minOrderValue = 0,
    this.stockQuantity = 0,
    this.applicableTiers,
    this.validFrom,
    this.validTo,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [
        id,
        code,
        title,
        description,
        pointCost,
        discountType,
        discountValue,
        maxDiscount,
        minOrderValue,
        stockQuantity,
        applicableTiers,
        validFrom,
        validTo,
        isActive,
      ];
}
