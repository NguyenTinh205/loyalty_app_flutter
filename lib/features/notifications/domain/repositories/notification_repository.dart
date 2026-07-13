import '../../data/models/notification_model.dart';

abstract class NotificationRepository {
  Future<List<NotificationModel>> getNotifications({int limit = 20, int offset = 0});
  Future<NotificationModel> markAsRead(int id);
  Future<void> markAllAsRead();
}
