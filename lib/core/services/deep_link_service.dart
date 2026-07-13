import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import '../di/injection.dart';
import '../../features/auth/presentation/controller/auth_bloc.dart';
import '../../features/points/presentation/controller/points_cubit.dart';
import '../routes/app_router.dart';
import '../../features/points/presentation/widgets/point_claim_dialogs.dart';

class DeepLinkService {
  final _appLinks = AppLinks();
  StreamSubscription? _linkSubscription;

  Future<void> initialize() async {
    // 1. Xử lý deep link khi ứng dụng khởi chạy từ trạng thái tắt hoàn toàn (Cold Start)
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        // Đợi một khoảng ngắn để app khởi tạo UI xong
        Future.delayed(const Duration(milliseconds: 1500), () {
          _handleDeepLink(initialUri);
        });
      }
    } catch (e) {
      debugPrint("Lỗi lấy initial deep link: $e");
    }

    // 2. Lắng nghe deep link khi ứng dụng đang chạy ở background hoặc foreground (Warm/Hot Start)
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        _handleDeepLink(uri);
      },
      onError: (err) {
        debugPrint("Lỗi stream deep link: $err");
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    debugPrint("Nhận Deep Link: $uri");
    if (uri.scheme == 'myapp' && uri.host == 'claim-points') {
      final token = uri.queryParameters['token'];
      if (token != null && token.isNotEmpty) {
        _startClaimPointsFlow(token);
      }
    }
  }

  void _startClaimPointsFlow(String token) {
    final context = rootNavigatorKey.currentContext;
    if (context == null) {
      debugPrint("Không tìm thấy root context để hiển thị UI tích điểm.");
      return;
    }

    // Kiểm tra đăng nhập
    final authBloc = sl<AuthBloc>();
    final isAuthenticated = authBloc.state.isAuthenticated;

    if (!isAuthenticated) {
      PointClaimDialogs.showError(
        context: context,
        message: "Bạn chưa đăng nhập. Vui lòng đăng nhập vào ứng dụng để thực hiện tích lũy điểm.",
      );
      return;
    }

    // Reset trạng thái trước khi load để tránh xung đột
    sl<PointsCubit>().reset();
    // Gọi API xem trước tích điểm
    sl<PointsCubit>().loadPreview(token);
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
