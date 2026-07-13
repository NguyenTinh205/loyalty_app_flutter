import '../../domain/entities/invoice.dart';
import '../../domain/entities/member.dart';
import '../../domain/entities/membership_tier.dart';
import '../../domain/entities/point_transaction.dart';
import '../../domain/entities/voucher.dart';
import '../../domain/entities/redeem_result.dart';
import '../../domain/entities/member_voucher.dart';
import '../../domain/repositories/loyalty_repository.dart';

class MockLoyaltyRepository implements LoyaltyRepository {
  @override
  Future<Member> getMemberProfile() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Member(
      id: 1,
      phoneNumber: '0987654321',
      fullName: 'Nguyễn Văn A',
      email: 'vana@example.com',
      currentPoints: 450,
      totalAccumulatedPoints: 1250,
      barcode: 'MEMBER-123456789',
      tier: const MembershipTier(
        id: 2,
        tierName: 'Gold Member',
        minPoints: 1000,
        pointMultiplier: 1.5,
        colorCode: '#FFD700',
        benefits: 'Giảm 10% cho mọi hóa đơn, Tặng bánh sinh nhật.',
      ),
    );
  }

  @override
  Future<List<Voucher>> getAvailableVouchers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Voucher(
        id: 1,
        code: 'MATCHA50',
        title: 'Giảm 50k cho dòng Matcha',
        description: 'Áp dụng cho tất cả các loại đồ uống Matcha tại cửa hàng.',
        pointCost: 100,
        discountType: DiscountType.fixed,
        discountValue: 50000,
        minOrderValue: 100000,
        validTo: DateTime.now().add(const Duration(days: 30)),
      ),
      Voucher(
        id: 2,
        code: 'MATCHA_CAKE',
        title: 'Tặng 1 Mousse Matcha',
        description: 'Áp dụng khi mua kèm 1 đồ uống size L bất kỳ.',
        pointCost: 200,
        discountType: DiscountType.fixed,
        discountValue: 45000,
        validTo: DateTime.now().add(const Duration(days: 15)),
      ),
      Voucher(
        id: 3,
        code: 'MATCHA_FRESH',
        title: 'Giảm 20% cho Matcha Đá Xay',
        description: 'Thưởng thức hương vị tươi mát từ Nhật Bản.',
        pointCost: 150,
        discountType: DiscountType.percent,
        discountValue: 20,
        maxDiscount: 50000,
        validTo: DateTime.now().add(const Duration(days: 7)),
      ),
    ];
  }

  @override
  Future<List<Voucher>> getRedeemableVouchers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Voucher(
        id: 1,
        code: 'MATCHA50',
        title: 'Giảm 50k cho dòng Matcha',
        description: 'Áp dụng cho tất cả các loại đồ uống Matcha tại cửa hàng.',
        pointCost: 100,
        discountType: DiscountType.fixed,
        discountValue: 50000,
        minOrderValue: 100000,
        validTo: DateTime.now().add(const Duration(days: 30)),
        canRedeem: true,
        hasEnoughPoints: true,
        isTierEligible: true,
      ),
      Voucher(
        id: 2,
        code: 'MATCHA_CAKE',
        title: 'Tặng 1 Mousse Matcha',
        description: 'Áp dụng khi mua kèm 1 đồ uống size L bất kỳ.',
        pointCost: 200,
        discountType: DiscountType.fixed,
        discountValue: 45000,
        validTo: DateTime.now().add(const Duration(days: 15)),
        canRedeem: true,
        hasEnoughPoints: true,
        isTierEligible: true,
      ),
      Voucher(
        id: 3,
        code: 'MATCHA_FRESH',
        title: 'Giảm 20% cho Matcha Đá Xay',
        description: 'Thưởng thức hương vị tươi mát từ Nhật Bản.',
        pointCost: 500,
        discountType: DiscountType.percent,
        discountValue: 20,
        maxDiscount: 50000,
        validTo: DateTime.now().add(const Duration(days: 7)),
        canRedeem: false,
        hasEnoughPoints: false,
        isTierEligible: true,
        pointsNeededToRedeem: 50,
      ),
    ];
  }

  @override
  Future<RedeemResult> redeemVoucher(int voucherId) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return RedeemResult(
      memberVoucherId: 101,
      voucherCode: 'MOCK-CODE-123',
      expiryDate: DateTime.now().add(const Duration(days: 30)),
      remainingPoints: 350,
    );
  }

  @override
  Future<List<MemberVoucher>> getMyVouchers({String? status}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final allVouchers = [
      MemberVoucher(
        id: 1,
        code: 'MATCHA50-OWNED',
        status: 'AVAILABLE',
        expiryDate: DateTime.now().add(const Duration(days: 10)),
        voucher: Voucher(
          id: 1,
          code: 'MATCHA50',
          title: 'Giảm 50k cho dòng Matcha',
          description: 'Áp dụng cho tất cả các loại đồ uống Matcha tại cửa hàng.',
          pointCost: 100,
          discountType: DiscountType.fixed,
          discountValue: 50000,
          minOrderValue: 100000,
        ),
      ),
      MemberVoucher(
        id: 2,
        code: 'MATCHA_CAKE-USED',
        status: 'USED',
        expiryDate: DateTime.now().subtract(const Duration(days: 2)),
        usedAt: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
        voucher: Voucher(
          id: 2,
          code: 'MATCHA_CAKE',
          title: 'Tặng 1 Mousse Matcha',
          description: 'Áp dụng khi mua kèm 1 đồ uống size L bất kỳ.',
          pointCost: 200,
          discountType: DiscountType.fixed,
          discountValue: 45000,
        ),
      ),
      MemberVoucher(
        id: 3,
        code: 'MATCHA_FRESH-EXPIRED',
        status: 'EXPIRED',
        expiryDate: DateTime.now().subtract(const Duration(days: 5)),
        voucher: Voucher(
          id: 3,
          code: 'MATCHA_FRESH',
          title: 'Giảm 20% cho Matcha Đá Xay',
          description: 'Thưởng thức hương vị tươi mát từ Nhật Bản.',
          pointCost: 150,
          discountType: DiscountType.percent,
          discountValue: 20,
          maxDiscount: 50000,
        ),
      ),
    ];
    if (status != null) {
      return allVouchers.where((v) => v.status == status).toList();
    }
    return allVouchers;
  }

  @override
  Future<List<PointTransaction>> getPointHistory() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return [
      PointTransaction(
        id: 1,
        memberId: 1,
        transactionType: PointTransactionType.earn,
        points: 50,
        description: 'Tích điểm từ hóa đơn #INV-001',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      PointTransaction(
        id: 2,
        memberId: 1,
        transactionType: PointTransactionType.redeem,
        points: 100,
        description: 'Đổi Voucher COFFEE50',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      PointTransaction(
        id: 3,
        memberId: 1,
        transactionType: PointTransactionType.earn,
        points: 120,
        description: 'Tích điểm từ hóa đơn #INV-002',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      PointTransaction(
        id: 4,
        memberId: 1,
        transactionType: PointTransactionType.adjust,
        points: 50,
        description: 'Thưởng điểm nhân dịp sinh nhật',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      PointTransaction(
        id: 5,
        memberId: 1,
        transactionType: PointTransactionType.earn,
        points: 80,
        multiplierApplied: 1.5,
        description: 'Tích điểm từ hóa đơn #INV-003 (Gold x1.5)',
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
      ),
      PointTransaction(
        id: 6,
        memberId: 1,
        transactionType: PointTransactionType.expire,
        points: 30,
        description: 'Điểm hết hạn (hết hạn vào 31/05)',
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
    ];
  }

  @override
  Future<List<Invoice>> getInvoiceHistory() async {
    await Future.delayed(const Duration(milliseconds: 700));
    return [
      Invoice(
        id: 1,
        invoiceCode: 'INV-2025-0012',
        employeeName: 'Trần Thị B',
        branchName: 'Chi nhánh Quận 1 - Lê Lợi',
        subTotal: 185000,
        discountAmount: 0,
        voucherDiscount: 50000,
        finalAmount: 145000,
        pointsEarned: 50,
        pointsMultiplier: 1.5,
        paymentMethod: PaymentMethod.momo,
        status: InvoiceStatus.completed,
        tableNumber: 'T-05',
        taxAmount: 9000,
        serviceCharge: 11000,
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        details: const [
          InvoiceDetail(id: 1, invoiceId: 1, productName: 'Matcha Latte Size L', quantity: 2, unitPrice: 55000),
          InvoiceDetail(id: 2, invoiceId: 1, productName: 'Mousse Matcha (bánh)', quantity: 1, unitPrice: 45000),
          InvoiceDetail(id: 3, invoiceId: 1, productName: 'Bánh Bông Lan Trứng Muối', quantity: 1, unitPrice: 30000),
        ],
      ),
      Invoice(
        id: 2,
        invoiceCode: 'INV-2025-0009',
        employeeName: 'Lê Văn C',
        branchName: 'Chi nhánh Quận 3 - Võ Văn Tần',
        subTotal: 320000,
        discountAmount: 20000,
        voucherDiscount: 0,
        finalAmount: 300000,
        pointsEarned: 120,
        pointsMultiplier: 1.5,
        paymentMethod: PaymentMethod.card,
        status: InvoiceStatus.completed,
        tableNumber: 'T-02',
        taxAmount: 15000,
        serviceCharge: 17000,
        createdAt: DateTime.now().subtract(const Duration(days: 5, hours: 1)),
        details: const [
          InvoiceDetail(id: 4, invoiceId: 2, productName: 'Matcha Đá Xay Size L', quantity: 3, unitPrice: 65000),
          InvoiceDetail(id: 5, invoiceId: 2, productName: 'Matcha Espresso', quantity: 2, unitPrice: 55000),
          InvoiceDetail(id: 6, invoiceId: 2, productName: 'Croissant Bơ', quantity: 1, unitPrice: 35000),
          InvoiceDetail(id: 7, invoiceId: 2, productName: 'Cheesecake Matcha', quantity: 1, unitPrice: 45000),
        ],
      ),
      Invoice(
        id: 3,
        invoiceCode: 'INV-2025-0007',
        employeeName: 'Nguyễn Thị D',
        branchName: 'Chi nhánh Bình Thạnh - Đinh Tiên Hoàng',
        subTotal: 110000,
        discountAmount: 0,
        voucherDiscount: 0,
        finalAmount: 110000,
        pointsEarned: 80,
        pointsMultiplier: 1.5,
        paymentMethod: PaymentMethod.transfer,
        status: InvoiceStatus.completed,
        tableNumber: 'T-08',
        taxAmount: 0,
        serviceCharge: 0,
        createdAt: DateTime.now().subtract(const Duration(days: 14, hours: 5)),
        details: const [
          InvoiceDetail(id: 8, invoiceId: 3, productName: 'Hojicha Latte Size M', quantity: 2, unitPrice: 50000),
          InvoiceDetail(id: 9, invoiceId: 3, productName: 'Cookie Matcha', quantity: 2, unitPrice: 15000),
        ],
      ),
      Invoice(
        id: 4,
        invoiceCode: 'INV-2025-0003',
        employeeName: 'Phạm Hoàng E',
        branchName: 'Chi nhánh Quận 1 - Lê Lợi',
        subTotal: 250000,
        discountAmount: 0,
        voucherDiscount: 0,
        finalAmount: 250000,
        pointsEarned: 0,
        pointsMultiplier: 1.0,
        paymentMethod: PaymentMethod.cash,
        status: InvoiceStatus.cancelled,
        tableNumber: null,
        taxAmount: 0,
        serviceCharge: 0,
        createdAt: DateTime.now().subtract(const Duration(days: 21, hours: 2)),
        details: const [
          InvoiceDetail(id: 10, invoiceId: 4, productName: 'Set Matcha 4 người', quantity: 1, unitPrice: 250000),
        ],
      ),
    ];
  }

  @override
  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String dob,
    required String gender,
  }) async {
    // Không làm gì cả đối với Mock
  }
}
