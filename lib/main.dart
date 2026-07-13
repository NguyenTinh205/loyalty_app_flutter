import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'core/di/injection.dart' as di;
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/services/notification_service.dart';
import 'features/auth/presentation/controller/auth_bloc.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/points/presentation/controller/points_cubit.dart';
import 'features/points/presentation/widgets/points_listener_wrapper.dart';
import 'core/services/deep_link_service.dart';

// Handler xử lý thông báo nhận được khi ứng dụng đang ở chế độ background hoặc đã tắt
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Nhận thông báo khi ứng dụng chạy ngầm/tắt: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await di.init();
  
  // Khởi tạo kênh Notification & Firebase
  await NotificationService().initialize();
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  await initializeDateFormatting('vi', null);
  di.sl<AuthBloc>().add(CheckAuthStatus());
  
  // Khởi tạo dịch vụ Deep Link toàn cục
  await DeepLinkService().initialize();
  
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TiVi Buffet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
      scrollBehavior: AppScrollBehavior(),
      builder: (context, child) {
        return BlocProvider<PointsCubit>(
          create: (context) => di.sl<PointsCubit>(),
          child: PointsListenerWrapper(child: child!),
        );
      },
    );
  }
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}
