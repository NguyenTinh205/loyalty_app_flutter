import 'package:loyalty_app/core/network/dio_client.dart';
import '../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<NotificationModel>> getNotifications({int limit = 20, int offset = 0});
  Future<NotificationModel> markAsRead(int id);
  Future<void> markAllAsRead();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final DioClient dioClient;

  NotificationRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<NotificationModel>> getNotifications({int limit = 20, int offset = 0}) async {
    final response = await dioClient.dio.get(
      '/api/member/notifications',
      queryParameters: {'limit': limit, 'offset': offset},
    );
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<NotificationModel> markAsRead(int id) async {
    final response = await dioClient.dio.patch('/api/member/notifications/$id/read');
    return NotificationModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> markAllAsRead() async {
    await dioClient.dio.patch('/api/member/notifications/read-all');
  }
}
