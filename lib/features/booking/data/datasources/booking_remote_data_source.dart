import 'package:dio/dio.dart';

abstract class BookingRemoteDataSource {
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

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final Dio dio;

  BookingRemoteDataSourceImpl(this.dio);

  @override
  Future<Map<String, dynamic>> createReservation({
    required int branchId,
    required String reservationTime,
    required int guestCount,
    String? note,
  }) async {
    final response = await dio.post(
      '/api/member/reservations',
      data: {
        'branch_id': branchId,
        'reservation_time': reservationTime,
        'guest_count': guestCount,
        'note': note ?? '',
      },
    );

    if (response.data['success'] == true) {
      return response.data['data'] as Map<String, dynamic>;
    } else {
      throw Exception(response.data['message'] ?? 'Tạo lịch đặt bàn thất bại');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getReservations({
    String? status,
    int? page,
    int? limit,
  }) async {
    final response = await dio.get(
      '/api/member/reservations',
      queryParameters: {
        if (status != null) 'status': status,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      },
    );

    if (response.data['success'] == true) {
      final list = response.data['data']['reservations'] as List;
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception(response.data['message'] ?? 'Lấy danh sách đặt bàn thất bại');
    }
  }

  @override
  Future<bool> cancelReservation(int reservationId) async {
    final response = await dio.patch(
      '/api/member/reservations/$reservationId/cancel',
      data: {
        'cancel_reason': 'Khách hàng chủ động hủy đặt bàn',
      },
    );
    return response.data['success'] == true;
  }
}
