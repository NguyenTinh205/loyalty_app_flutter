import 'package:equatable/equatable.dart';

enum InvoiceStatus { completed, cancelled, refunded }

enum PaymentMethod { cash, card, transfer, momo, vnpay }

class InvoiceDetail extends Equatable {
  final int id;
  final int invoiceId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final int? productId;

  const InvoiceDetail({
    required this.id,
    required this.invoiceId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.productId,
  });

  double get totalPrice => quantity * unitPrice;

  @override
  List<Object?> get props => [id, invoiceId, productName, quantity, unitPrice, productId];
}

class Invoice extends Equatable {
  final int id;
  final String invoiceCode;
  final int? employeeId;
  final String? employeeName;
  final int? branchId;
  final String? branchName;
  final double subTotal;
  final double discountAmount;
  final double voucherDiscount;
  final double finalAmount;
  final int pointsEarned;
  final double pointsMultiplier;
  final PaymentMethod? paymentMethod;
  final InvoiceStatus status;
  final DateTime createdAt;
  final String? tableNumber;
  final double taxAmount;
  final double serviceCharge;
  final List<InvoiceDetail> details;

  const Invoice({
    required this.id,
    required this.invoiceCode,
    this.employeeId,
    this.employeeName,
    this.branchId,
    this.branchName,
    required this.subTotal,
    this.discountAmount = 0,
    this.voucherDiscount = 0,
    required this.finalAmount,
    this.pointsEarned = 0,
    this.pointsMultiplier = 1.0,
    this.paymentMethod,
    this.status = InvoiceStatus.completed,
    required this.createdAt,
    this.tableNumber,
    this.taxAmount = 0,
    this.serviceCharge = 0,
    this.details = const [],
  });

  @override
  List<Object?> get props => [
        id,
        invoiceCode,
        employeeId,
        branchId,
        subTotal,
        finalAmount,
        pointsEarned,
        status,
        createdAt,
      ];
}
