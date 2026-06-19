import '../entities/invoice.dart';
import '../entities/member.dart';
import '../entities/point_transaction.dart';
import '../entities/voucher.dart';

abstract class LoyaltyRepository {
  Future<Member> getMemberProfile();
  Future<List<Voucher>> getAvailableVouchers();
  Future<List<PointTransaction>> getPointHistory();
  Future<List<Invoice>> getInvoiceHistory();
  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String dob,
    required String gender,
  });
}
