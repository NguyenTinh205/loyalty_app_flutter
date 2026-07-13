import '../../domain/entities/invoice.dart';

class InvoiceDetailModel extends InvoiceDetail {
  const InvoiceDetailModel({
    required super.id,
    required super.invoiceId,
    required super.productName,
    required super.quantity,
    required super.unitPrice,
    super.productId,
  });

  factory InvoiceDetailModel.fromJson(Map<String, dynamic> json) {
    return InvoiceDetailModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      invoiceId: int.tryParse(json['invoice_id']?.toString() ?? '') ?? 0,
      productName: json['product_name']?.toString() ?? '',
      quantity: int.tryParse(json['quantity']?.toString() ?? '') ?? 0,
      unitPrice: double.tryParse(json['unit_price']?.toString() ?? '') ?? 0.0,
      productId: json['product_id'] != null ? int.tryParse(json['product_id'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'product_id': productId,
    };
  }
}

class InvoiceModel extends Invoice {
  const InvoiceModel({
    required super.id,
    required super.invoiceCode,
    super.employeeId,
    super.employeeName,
    super.branchId,
    super.branchName,
    required super.subTotal,
    super.discountAmount = 0,
    super.voucherDiscount = 0,
    required super.finalAmount,
    super.pointsEarned = 0,
    super.pointsMultiplier = 1.0,
    super.paymentMethod,
    super.status = InvoiceStatus.completed,
    required super.createdAt,
    super.tableNumber,
    super.taxAmount = 0,
    super.serviceCharge = 0,
    super.details = const [],
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    InvoiceStatus status = InvoiceStatus.completed;
    final statusStr = json['status']?.toString().toUpperCase();
    if (statusStr == 'CANCELLED' || statusStr == 'FAILED' || statusStr == 'DRAFT') {
      status = InvoiceStatus.cancelled;
    } else if (statusStr == 'REFUNDED') {
      status = InvoiceStatus.refunded;
    }

    PaymentMethod? paymentMethod;
    final pm = json['payment_method']?.toString().toLowerCase();
    if (pm == 'cash') {
      paymentMethod = PaymentMethod.cash;
    } else if (pm == 'card') {
      paymentMethod = PaymentMethod.card;
    } else if (pm == 'transfer') {
      paymentMethod = PaymentMethod.transfer;
    } else if (pm == 'momo') {
      paymentMethod = PaymentMethod.momo;
    } else if (pm == 'vnpay' || pm == 'payos') {
      paymentMethod = PaymentMethod.vnpay;
    }

    final itemsJson = (json['items'] ?? json['details']) as List?;
    final details = itemsJson != null
        ? itemsJson.map((e) => InvoiceDetailModel.fromJson(Map<String, dynamic>.from(e as Map))).toList()
        : const <InvoiceDetail>[];

    return InvoiceModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      invoiceCode: json['invoice_code']?.toString() ?? '',
      employeeId: json['employee_id'] != null ? int.tryParse(json['employee_id'].toString()) : null,
      employeeName: json['employee_name']?.toString(),
      branchId: json['branch_id'] != null ? int.tryParse(json['branch_id'].toString()) : null,
      branchName: json['branch_name']?.toString(),
      subTotal: double.tryParse(json['sub_total']?.toString() ?? '') ?? 0.0,
      discountAmount: double.tryParse(json['discount_amount']?.toString() ?? '') ?? 0.0,
      voucherDiscount: double.tryParse(json['voucher_discount']?.toString() ?? '') ?? 0.0,
      finalAmount: double.tryParse(json['final_amount']?.toString() ?? '') ?? 0.0,
      pointsEarned: int.tryParse(json['points_earned']?.toString() ?? 
                                 json['pointsEarned']?.toString() ?? 
                                 json['points']?.toString() ?? 
                                 json['expected_points']?.toString() ?? 
                                 json['expectedPoints']?.toString() ?? 
                                 json['invoice']?['points_earned']?.toString() ?? 
                                 json['invoice']?['pointsEarned']?.toString() ?? 
                                 json['invoice']?['points']?.toString() ?? 
                                 '') ?? 0,
      pointsMultiplier: double.tryParse(json['points_multiplier']?.toString() ?? 
                                     json['pointsMultiplier']?.toString() ?? 
                                     json['point_multiplier']?.toString() ?? 
                                     json['pointMultiplier']?.toString() ?? 
                                     json['invoice']?['points_multiplier']?.toString() ?? 
                                     json['invoice']?['pointsMultiplier']?.toString() ?? 
                                     json['invoice']?['point_multiplier']?.toString() ?? 
                                     json['invoice']?['pointMultiplier']?.toString() ?? 
                                     '') ?? 1.0,
      paymentMethod: paymentMethod,
      status: status,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'].toString()) : DateTime.now(),
      tableNumber: json['table_number']?.toString(),
      taxAmount: double.tryParse(json['tax_amount']?.toString() ?? '') ?? 0.0,
      details: details,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_code': invoiceCode,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'branch_id': branchId,
      'branch_name': branchName,
      'sub_total': subTotal,
      'discount_amount': discountAmount,
      'voucher_discount': voucherDiscount,
      'final_amount': finalAmount,
      'points_earned': pointsEarned,
      'points_multiplier': pointsMultiplier,
      'payment_method': paymentMethod?.toString().split('.').last,
      'status': status.toString().split('.').last.toUpperCase(),
      'created_at': createdAt.toIso8601String(),
      'table_number': tableNumber,
      'tax_amount': taxAmount,
      'service_charge': serviceCharge,
      'details': details.map((d) {
        if (d is InvoiceDetailModel) {
          return d.toJson();
        }
        return {
          'id': d.id,
          'invoice_id': d.invoiceId,
          'product_name': d.productName,
          'quantity': d.quantity,
          'unit_price': d.unitPrice,
          'product_id': d.productId,
        };
      }).toList(),
    };
  }
}
