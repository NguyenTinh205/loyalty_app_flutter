import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../di/injection.dart';
import '../storage/token_storage.dart';

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    // Nếu chạy trên Web, bỏ qua khởi tạo Firebase/FCM để tránh lỗi thiếu Web Options
    if (kIsWeb) {
      print('Đang chạy trên nền tảng Web: Bỏ qua cấu hình Firebase Cloud Messaging.');
      return;
    }

    if (_isInitialized) return;

    try {
      print('Bắt đầu khởi tạo Firebase & Notifications...');
      
      // 1. Khởi tạo Firebase Core
      await Firebase.initializeApp();

      // Khởi tạo FirebaseMessaging instance sau khi Firebase đã được setup thành công
      _fcm = FirebaseMessaging.instance;

      // 2. Xin quyền nhận thông báo đẩy
      NotificationSettings settings = await _fcm!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      print('Quyền thông báo của người dùng: ${settings.authorizationStatus}');

      // Lấy và in đầy đủ thông tin thiết bị và FCM Token
      await printDeviceAndNotificationInfo();

      // 3. Thiết lập hiển thị Notification trong app (Foreground)
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      
      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
      );

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // Xử lý khi click vào thông báo local
          print('Người dùng click vào thông báo: ${response.payload}');
        },
      );

      // Tạo kênh thông báo cho Android (Android 8.0+)
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'tivi_buffet_channel', // id
        'Thông báo TiVi Buffet', // title
        description: 'Kênh nhận thông báo tích điểm, ưu đãi từ TiVi Buffet.', // description
        importance: Importance.max,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      // 4. Lắng nghe tin nhắn khi App ở trạng thái Foreground (đang mở)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        RemoteNotification? notification = message.notification;
        AndroidNotification? android = message.notification?.android;

        if (notification != null && android != null) {
          _localNotifications.show(
            notification.hashCode,
            notification.title,
            notification.body,
            NotificationDetails(
              android: AndroidNotificationDetails(
                channel.id,
                channel.name,
                channelDescription: channel.description,
                icon: '@mipmap/ic_launcher',
                importance: Importance.max,
                priority: Priority.high,
              ),
            ),
            payload: message.data.toString(),
          );
        }
      });

      // 5. Lắng nghe khi người dùng bấm vào thông báo mở App từ trạng thái tắt/chạy ngầm
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('Người dùng mở App từ thông báo: ${message.notification?.title}');
      });

      _isInitialized = true;
      print('Khởi tạo Firebase & Notifications THÀNH CÔNG!');
    } catch (e, stacktrace) {
      print('❌ LỖI KHỞI TẠO FIREBASE/NOTIFICATIONS: $e');
      print(stacktrace);
    }
  }

  Future<String?> getFCMToken() async {
    try {
      if (_fcm == null) {
        print('FCM chưa được khởi tạo, không thể lấy Token.');
        return null;
      }
      print('Đang gửi yêu cầu lấy FCM Token từ Google Firebase...');
      return await _fcm!.getToken().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('⚠️ Quá thời gian lấy FCM Token (Timeout 10s). Thiết bị có thể thiếu Google Play Services hoặc lỗi mạng.');
          return '';
        },
      );
    } catch (e) {
      print('Lỗi lấy FCM Token: $e');
      return null;
    }
  }

  Future<void> printDeviceAndNotificationInfo() async {
    if (kIsWeb) return;
    try {
      final info = await getDeviceAndNotificationInfo();
      print('====================== [DEVICE & FCM INFO] ======================');
      print('FCM Token:   ${info['fcmToken']}');
      print('Device ID:   ${info['deviceId']}');
      print('Platform:    ${info['platform']}');
      print('Device Name: ${info['deviceName']}');
      print('OS Version:  ${info['osVersion']}');
      print('App Version: ${info['appVersion']}');
      print('Language:    ${info['language']}');
      print('=================================================================');
    } catch (e) {
      print('Lỗi lấy thông tin thiết bị: $e');
    }
  }

  Future<Map<String, String>> getDeviceAndNotificationInfo() async {
    Map<String, String> info = {};
    if (kIsWeb) return info;
    try {
      String? token = await getFCMToken();
      info['fcmToken'] = token ?? '';
      
      String deviceId = 'unknown';
      String deviceName = 'unknown';
      String osVersion = 'unknown';
      
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id;
        deviceName = androidInfo.model;
        osVersion = 'Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? 'unknown';
        deviceName = iosInfo.name;
        osVersion = 'iOS ${iosInfo.systemVersion}';
      }

      final packageInfo = await PackageInfo.fromPlatform();
      info['deviceId'] = deviceId;
      info['platform'] = Platform.isAndroid ? 'ANDROID' : 'IOS';
      info['deviceName'] = deviceName;
      info['osVersion'] = osVersion;
      info['appVersion'] = packageInfo.version;
      info['language'] = Platform.localeName;

      final tokenStorage = sl<TokenStorage>();
      final access = await tokenStorage.getAccessToken();
      final refresh = await tokenStorage.getRefreshToken();
      info['stored_access_token'] = (access != null && access.isNotEmpty) ? access : 'CHƯA LƯU';
      info['stored_refresh_token'] = (refresh != null && refresh.isNotEmpty) ? refresh : 'CHƯA LƯU';
    } catch (e) {
      print('Error getting device info: $e');
    }
    return info;
  }
}
