abstract class BookingRepository {
  Future<Map<String, dynamic>> createReservation({
    required int branchId,
    required String reservationTime,
    required int guestCount,
    String? note,
  });

  Future<List<Map<String, dynamic>>> getReservations({
    String? status,
    int? page,
    int? limit,
  });

  Future<bool> cancelReservation(int reservationId);
}
