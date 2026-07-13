import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_router.dart';
import '../controller/points_cubit.dart';
import '../controller/points_state.dart';
import 'point_claim_dialogs.dart';

class PointsListenerWrapper extends StatelessWidget {
  final Widget child;

  const PointsListenerWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PointsCubit, PointsState>(
      listener: (context, state) {
        final navContext = rootNavigatorKey.currentContext;
        if (navContext == null) return;

        if (state is PointsPreviewLoading) {
          PointClaimDialogs.showLoading(navContext, "Đang tải thông tin hóa đơn...");
        } else if (state is PointsPreviewSuccess) {
          PointClaimDialogs.hideLoading(navContext);
          if (state.preview.action == 'SELF_PAYMENT') {
            navContext.push('/invoice-checkout', extra: state.token);
          } else {
            PointClaimDialogs.showPreviewBottomSheet(
              context: navContext,
              preview: state.preview,
              token: state.token,
            );
          }
        } else if (state is PointsClaimLoading) {
          PointClaimDialogs.showLoading(navContext, "Đang thực hiện tích lũy điểm...");
        } else if (state is PointsClaimSuccess) {
          PointClaimDialogs.hideLoading(navContext);
          PointClaimDialogs.showSuccess(
            context: navContext,
            result: state.result,
          );
        } else if (state is PointsFailure) {
          PointClaimDialogs.hideLoading(navContext);
          PointClaimDialogs.showError(
            context: navContext,
            message: state.errorMessage,
          );
        }
      },
      child: child,
    );
  }
}
