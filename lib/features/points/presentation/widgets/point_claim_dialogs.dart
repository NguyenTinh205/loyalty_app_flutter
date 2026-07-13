import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/point_preview_model.dart';
import '../../data/models/point_claim_result_model.dart';
import '../controller/points_cubit.dart';

class PointClaimDialogs {
  // 1. Hiển thị Loading Dialog
  static void showLoading(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
                    strokeWidth: 3.5,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  message,
                  style: AppTextStyles.bodyM.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Đóng loading dialog hiện tại
  static void hideLoading(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  // 2. Bật BottomSheet Preview thông tin hóa đơn và điểm dự kiến
  static void showPreviewBottomSheet({
    required BuildContext context,
    required PointPreviewModel preview,
    required String token,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        final formattedAmount = NumberFormat.currency(
          locale: 'vi_VN',
          symbol: 'đ',
          decimalDigits: 0,
        ).format(preview.finalAmount);

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 15,
                spreadRadius: 1,
                offset: Offset(0, -2),
              )
            ],
          ),
          padding: EdgeInsets.only(
            top: 16,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(bottomSheetContext).padding.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thanh kéo nhỏ ở trên
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.grey300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
                      color: AppColors.gold,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "Thông Tin Tích Điểm",
                    style: AppTextStyles.h3.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Card thông tin hóa đơn cao cấp
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.grey200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    _buildInfoRow("Mã hóa đơn:", preview.invoiceCode, isBoldValue: true),
                    const Divider(height: 24, color: AppColors.grey200, thickness: 1),
                    _buildInfoRow("Tổng thanh toán:", formattedAmount),
                    const Divider(height: 24, color: AppColors.grey200, thickness: 1),
                    _buildInfoRow(
                      "Hệ số nhân hạng thẻ:",
                      "x${preview.pointMultiplier.toStringAsFixed(1)}",
                      valueColor: AppColors.gold,
                      isBoldValue: true,
                    ),
                    const Divider(height: 24, color: AppColors.grey200, thickness: 1),
                    _buildInfoRow(
                      "Điểm tích lũy dự kiến:",
                      "+${preview.expectedPoints} điểm",
                      valueColor: AppColors.gold,
                      isBoldValue: true,
                      valueStyle: AppTextStyles.h3.copyWith(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // Nút hành động đồng bộ
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(bottomSheetContext),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppColors.gold, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Hủy",
                        style: AppTextStyles.button.copyWith(
                          color: AppColors.gold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Đóng BottomSheet trước khi gọi Confirm Claim
                        Navigator.pop(bottomSheetContext);
                        context.read<PointsCubit>().confirmClaim(token);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold.withOpacity(0.08),
                        foregroundColor: AppColors.gold,
                        side: const BorderSide(color: AppColors.gold, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Nhận Điểm",
                        style: AppTextStyles.button.copyWith(
                          color: AppColors.gold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // 3. Hiển thị Dialog tích điểm thành công / thăng hạng
  static void showSuccess({
    required BuildContext context,
    required PointClaimResultModel result,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final isUpgraded = result.isUpgraded;

        return Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 10,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 76, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isUpgraded ? "THĂNG HẠNG THÀNH CÔNG!" : "TÍCH ĐIỂM THÀNH CÔNG!",
                      style: AppTextStyles.h3.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.gold,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isUpgraded
                          ? "Chúc mừng bạn đã thăng hạng lên thẻ ${result.newTierName}!"
                          : "Bạn đã tích lũy thành công ${result.pointsEarned} điểm vào tài khoản thành viên.",
                      style: AppTextStyles.bodyM.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Điểm hiện tại: ${result.currentPoints} điểm",
                        style: AppTextStyles.bodyM.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold.withOpacity(0.08),
                          foregroundColor: AppColors.gold,
                          side: const BorderSide(color: AppColors.gold, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          "Tuyệt vời",
                          style: AppTextStyles.button.copyWith(
                            fontSize: 15,
                            color: AppColors.gold,
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              // Icon hoặc Lottie chúc mừng ở phía trên
              Positioned(
                top: -50,
                child: isUpgraded
                    ? Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Lottie.network(
                          'https://lottie.host/9f5c40ee-c6eb-460d-83cb-f75e3c79c85a/5Qo6N4npxI.json', // Hiệu ứng pháo hoa giấy confetti (link mới)
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: const BoxDecoration(
                                color: AppColors.gold,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.workspace_premium_rounded, size: 50, color: Colors.white),
                            );
                          },
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            )
                          ],
                        ),
                        child: const Icon(
                          Icons.check_circle_outline_rounded,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
              ),
              // Hiệu ứng pháo hoa toàn màn hình (chỉ khi thăng hạng)
              if (isUpgraded)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Lottie.network(
                      'https://lottie.host/804d9c63-b183-4a1d-a51c-29ad9c4ee007/U2yC03gAcr.json', // Pháo hoa nở rộ (link mới)
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox.shrink(); // Fallback an toàn nếu link lỗi
                      },
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // 4. Hiển thị Dialog lỗi màu đỏ
  static void showError({
    required BuildContext context,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 28),
            const SizedBox(width: 10),
            Text(
              "Thất bại",
              style: AppTextStyles.h3.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: AppTextStyles.bodyM.copyWith(
            color: AppColors.textPrimary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              "Đóng",
              style: AppTextStyles.button.copyWith(
                color: AppColors.error,
                fontSize: 14,
              ),
            ),
          )
        ],
      ),
    );
  }

  // Helper xây dựng dòng thông tin trong BottomSheet
  static Widget _buildInfoRow(
    String label,
    String value, {
    bool isBoldValue = false,
    Color? valueColor,
    TextStyle? valueStyle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyM.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: valueStyle ??
              AppTextStyles.bodyM.copyWith(
                fontWeight: isBoldValue ? FontWeight.bold : FontWeight.w500,
                color: valueColor ?? AppColors.textPrimary,
              ),
        ),
      ],
    );
  }
}
