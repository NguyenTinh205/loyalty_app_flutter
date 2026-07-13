import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/history/presentation/screens/history_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/main/presentation/screens/main_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/rewards/presentation/screens/rewards_screen.dart';
import '../../features/rewards/presentation/screens/invoice_checkout_screen.dart';
import '../../features/booking/presentation/screens/booking_screen.dart';
import '../../features/booking/presentation/screens/booking_history_screen.dart';
import '../../features/home/presentation/screens/qr_scanner_screen.dart';
import '../../features/branches/presentation/screens/branches_screen.dart';
import '../../features/more/presentation/screens/more_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/auth/presentation/screens/complete_registration_screen.dart';
import '../../features/notifications/presentation/screens/notify_screen.dart';

import 'dart:async';
import '../network/alice_provider.dart';
import '../../features/auth/presentation/controller/auth_bloc.dart';
import '../../core/di/injection.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = () {
  final key = GlobalKey<NavigatorState>();
  alice.setNavigatorKey(key);
  return key;
}();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((dynamic _) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/home',
    navigatorKey: rootNavigatorKey,
    refreshListenable: GoRouterRefreshStream(sl<AuthBloc>().stream),
    redirect: (context, state) {
      final authBloc = sl<AuthBloc>();
      final isAuthenticated = authBloc.state.isAuthenticated;
      final isAuthPath = state.matchedLocation == '/login' ||
                         state.matchedLocation == '/otp' ||
                         state.matchedLocation == '/register';

      if (!isAuthenticated && !isAuthPath) {
        return '/login';
      }
      if (isAuthenticated && isAuthPath) {
        return '/home';
      }
      return null;
    },


    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final phone = state.extra as String;
          return OtpScreen(phone: phone);
        },
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) {
          final token = state.extra as String;
          return CompleteRegistrationScreen(registrationToken: token);
        },
      ),
      GoRoute(
        path: '/scan-qr',
        builder: (context, state) => const QRScannerScreen(),
      ),
      GoRoute(
        path: '/invoice-checkout',
        builder: (context, state) {
          final token = state.extra as String? ?? '';
          return InvoiceCheckoutScreen(token: token);
        },
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainScreen(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/booking',
            builder: (context, state) => const BookingScreen(),
          ),
          GoRoute(
            path: '/branches',
            builder: (context, state) => const BranchesScreen(),
          ),
          GoRoute(
            path: '/rewards',
            builder: (context, state) => const RewardsScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/more',
            builder: (context, state) => const MoreScreen(),
          ),
          GoRoute(
            path: '/booking-history',
            builder: (context, state) => const BookingHistoryScreen(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotifyScreen(),
          ),
        ],
      ),
    ],
  );
}
