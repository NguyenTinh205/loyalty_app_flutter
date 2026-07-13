import '../entities/invoice.dart';
import '../entities/member.dart';
import '../entities/point_transaction.dart';
import '../entities/voucher.dart';
import '../entities/redeem_result.dart';
import '../entities/member_voucher.dart';

abstract class LoyaltyRepository {
  Future<Member> getMemberProfile();
  Future<List<Voucher>> getAvailableVouchers();
  Future<List<Voucher>> getRedeemableVouchers();
  Future<RedeemResult> redeemVoucher(int voucherId);
  Future<List<MemberVoucher>> getMyVouchers({String? status});
  Future<List<PointTransaction>> getPointHistory();
  Future<List<Invoice>> getInvoiceHistory();
  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String dob,
    required String gender,
  });
}
