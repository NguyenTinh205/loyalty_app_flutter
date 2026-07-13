import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_data_source.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource remoteDataSource;

  BookingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Map<String, dynamic>> createReservation({
    required int branchId,
    required String reservationTime,
    required int guestCount,
    String? note,
  }) async {
    return await remoteDataSource.createReservation(
      branchId: branchId,
      reservationTime: reservationTime,
      guestCount: guestCount,
      note: note,
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getReservations({
    String? status,
    int? page,
    int? limit,
  }) async {
    return await remoteDataSource.getReservations(
      status: status,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<bool> cancelReservation(int reservationId) async {
    return await remoteDataSource.cancelReservation(reservationId);
  }
}
