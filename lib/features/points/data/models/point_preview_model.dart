import '../../../loyalty/data/models/voucher_model.dart';
import '../../../loyalty/data/models/invoice_model.dart';

class PointPreviewModel {
  final int invoiceId;
  final String invoiceCode;
  final double finalAmount;
  final int expectedPoints;
  final double pointMultiplier;
  final String? action;
  final String? invoiceStatus;
  final List<VoucherModel> vouchers;
  final List<Map<String, dynamic>> paymentMethods;
  final InvoiceModel? invoice;

  const PointPreviewModel({
    required this.invoiceId,
    required this.invoiceCode,
    required this.finalAmount,
    required this.expectedPoints,
    required this.pointMultiplier,
    this.action,
    this.invoiceStatus,
    this.vouchers = const [],
    this.paymentMethods = const [],
    this.invoice,
  });

  factory PointPreviewModel.fromJson(Map<String, dynamic> json) {
    // Parse vouchers
    List<VoucherModel> parsedVouchers = [];
    if (json['vouchers'] is List) {
      parsedVouchers = (json['vouchers'] as List)
          .map(
            (v) => VoucherModel.fromJson(Map<String, dynamic>.from(v as Map)),
          )
          .toList();
    }

    // Parse payment methods
    List<Map<String, dynamic>> parsedPaymentMethods = [];
    if (json['payment_methods'] is List) {
      parsedPaymentMethods = (json['payment_methods'] as List)
          .map((p) => Map<String, dynamic>.from(p as Map))
          .toList();
    }

    // Parse nested invoice if present
    InvoiceModel? parsedInvoice;
    if (json['invoice'] is Map) {
      parsedInvoice = InvoiceModel.fromJson(
        Map<String, dynamic>.from(json['invoice'] as Map),
      );
    } else if (json['data']?['invoice'] is Map) {
      parsedInvoice = InvoiceModel.fromJson(
        Map<String, dynamic>.from(json['data']['invoice'] as Map),
      );
    }

    return PointPreviewModel(
      invoiceId:
          int.tryParse(
            json['invoice_id']?.toString() ??
                json['invoice']?['id']?.toString() ??
                '',
          ) ??
          0,
      invoiceCode:
          json['invoice_code']?.toString() ??
          json['invoiceCode']?.toString() ??
          json['code']?.toString() ??
          json['invoice']?['invoice_code']?.toString() ??
          json['invoice']?['invoiceCode']?.toString() ??
          json['invoice']?['code']?.toString() ??
          '',
      finalAmount:
          double.tryParse(
            json['final_amount']?.toString() ??
                json['invoice']?['final_amount']?.toString() ??
                '',
          ) ??
          0.0,
      expectedPoints:
          int.tryParse(
            json['expected_points']?.toString() ??
                json['expectedPoints']?.toString() ??
                json['points_earned']?.toString() ??
                json['pointsEarned']?.toString() ??
                json['invoice']?['expected_points']?.toString() ??
                json['invoice']?['expectedPoints']?.toString() ??
                json['invoice']?['points_earned']?.toString() ??
                json['invoice']?['pointsEarned']?.toString() ??
                '',
          ) ??
          0,
      pointMultiplier:
          double.tryParse(
            json['point_multiplier']?.toString() ??
                json['pointMultiplier']?.toString() ??
                json['invoice']?['point_multiplier']?.toString() ??
                json['invoice']?['pointMultiplier']?.toString() ??
                '',
          ) ??
          1.0,
      action: json['action']?.toString(),
      invoiceStatus:
          json['invoice']?['status']?.toString() ??
          json['invoice_status']?.toString(),
      vouchers: parsedVouchers,
      paymentMethods: parsedPaymentMethods,
      invoice: parsedInvoice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'invoice_id': invoiceId,
      'invoice_code': invoiceCode,
      'final_amount': finalAmount,
      'expected_points': expectedPoints,
      'point_multiplier': pointMultiplier,
      'action': action,
      'invoice_status': invoiceStatus,
      'vouchers': vouchers.map((v) => v.toJson()).toList(),
      'payment_methods': paymentMethods,
      'invoice': invoice?.toJson(),
    };
  }
}
