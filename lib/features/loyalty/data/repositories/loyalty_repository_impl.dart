import '../../domain/entities/invoice.dart';
import '../../domain/entities/member.dart';
import '../../domain/entities/point_transaction.dart';
import '../../domain/entities/voucher.dart';
import '../../domain/repositories/loyalty_repository.dart';
import '../datasources/member_remote_data_source.dart';
import 'mock_loyalty_repository.dart';

class LoyaltyRepositoryImpl implements LoyaltyRepository {
  final MemberRemoteDataSource remoteDataSource;
  final MockLoyaltyRepository mockRepository; // Để tái sử dụng mock cho các API chưa viết

  LoyaltyRepositoryImpl({
    required this.remoteDataSource,
    required this.mockRepository,
  });

  @override
  Future<Member> getMemberProfile() async {
    return await remoteDataSource.getMemberCard();
  }

  @override
  Future<List<Voucher>> getAvailableVouchers() async {
    return await mockRepository.getAvailableVouchers();
  }

  @override
  Future<List<PointTransaction>> getPointHistory() async {
    return await mockRepository.getPointHistory();
  }

  @override
  Future<List<Invoice>> getInvoiceHistory() async {
    return await mockRepository.getInvoiceHistory();
  }

  @override
  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String dob,
    required String gender,
  }) async {
    await remoteDataSource.updateProfile(
      fullName: fullName,
      email: email,
      dob: dob,
      gender: gender,
    );
  }
}
