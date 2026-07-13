import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../features/loyalty/domain/entities/voucher.dart';
import '../../../../features/loyalty/domain/entities/redeem_result.dart';
import '../../../../features/loyalty/domain/entities/member_voucher.dart';
import '../controller/rewards_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'package:barcode_widget/barcode_widget.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  void _showRedeemSuccessDialog(BuildContext context, RedeemResult result) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                'Đổi Quà Thành Công!',
                style: AppTextStyles.h3.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Mã voucher của bạn là:',
                style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.grey200),
                ),
                child: Text(
                  result.voucherCode,
                  style: AppTextStyles.h2.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: AppColors.gold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (result.expiryDate != null)
                Text(
                  'Hạn sử dụng: ${result.expiryDate!.day}/${result.expiryDate!.month}/${result.expiryDate!.year}',
                  style: AppTextStyles.bodyS.copyWith(fontSize: 13, color: AppColors.textSecondary),
                ),
              const SizedBox(height: 8),
              Text(
                'Điểm còn lại: ${result.remainingPoints} Điểm',
                style: AppTextStyles.bodyM.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold.withOpacity(0.08),
                    foregroundColor: AppColors.gold,
                    side: const BorderSide(color: AppColors.gold, width: 1.5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Đóng',
                    style: AppTextStyles.button.copyWith(fontSize: 15, color: AppColors.gold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<RewardsBloc>()..add(FetchRewardsData()),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: const Color(0xFFFBF9F8),
          appBar: AppBar(
            backgroundColor: const Color(0xFFFBF9F8),
            elevation: 0,
            title: const Text(
              'Ưu đãi & Voucher',
              style: TextStyle(
                color: Color(0xFF000000),
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            centerTitle: true,
            bottom: const TabBar(
              labelColor: Color(0xFF000000),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Color(0xFF000000),
              indicatorWeight: 3,
              labelStyle: TextStyle(fontWeight: FontWeight.bold),
              tabs: [
                Tab(text: 'Đổi ưu đãi'),
                Tab(text: 'Voucher của tôi'),
              ],
            ),
          ),
          body: BlocListener<RewardsBloc, RewardsState>(
            listenWhen: (previous, current) =>
                previous.redeemStatus != current.redeemStatus,
            listener: (context, state) {
              if (state.redeemStatus == RedeemStatus.inProgress) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(color: Color(0xFF735C00)),
                  ),
                );
              } else if (state.redeemStatus == RedeemStatus.success) {
                // Đóng loading dialog
                Navigator.of(context, rootNavigator: true).pop();
                // Hiển thị dialog thành công
                if (state.redeemResult != null) {
                  _showRedeemSuccessDialog(context, state.redeemResult!);
                }
                // Tự động làm mới dữ liệu ưu đãi, điểm thành viên và danh sách voucher của tôi
                context.read<RewardsBloc>().add(FetchRewardsData());
                context.read<RewardsBloc>().add(FetchMyVouchers(state.currentVoucherFilter));
              } else if (state.redeemStatus == RedeemStatus.failure) {
                // Đóng loading dialog
                Navigator.of(context, rootNavigator: true).pop();
                // Hiển thị snackbar lỗi
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.redeemErrorMessage ?? 'Đã xảy ra lỗi'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const TabBarView(
              children: [RedeemTabWidget(), MyVouchersTab()],
            ),
          ),
        ),
      ),
    );
  }
}

class RedeemTabWidget extends StatelessWidget {
  const RedeemTabWidget({super.key});

  String _getMockImageUrl(int index) {
    final images = [
      'https://images.unsplash.com/photo-1543353071-10c8ba85a904?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1554118811-1e0d58224f24?q=80&w=600&auto=format&fit=crop',
    ];
    return images[index % images.length];
  }

  String _getDiscountTag(Voucher voucher) {
    if (voucher.discountType == DiscountType.percent) {
      return 'Tiết kiệm ${voucher.discountValue.toInt()}%';
    } else {
      final val = voucher.discountValue.toInt();
      if (val >= 1000) {
        return 'Giảm ${(val / 1000).toStringAsFixed(0)}k';
      }
      return 'Giảm $valđ';
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Không giới hạn';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return '$day/$month/$year';
  }

  void _showConfirmRedeemDialog(BuildContext context, Voucher voucher) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Xác nhận đổi voucher',
          style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        content: Text(
          'Bạn có chắc chắn muốn dùng ${voucher.pointCost} điểm để đổi ưu đãi "${voucher.title}" không?',
          style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Hủy',
              style: AppTextStyles.button.copyWith(fontSize: 14, color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<RewardsBloc>().add(
                RedeemVoucherRequested(voucher.id),
              );
            },
            child: Text(
              'Đồng ý',
              style: AppTextStyles.button.copyWith(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showVoucherDetailsBottomSheet({
    required BuildContext context,
    required Voucher voucher,
    required int index,
    required bool canRedeem,
    required bool isTierEligible,
    required bool hasEnoughPoints,
    required String? infoLabel,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              // Thanh kéo drag indicator
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              
              // Ảnh bìa
              SizedBox(
                height: 180,
                width: double.infinity,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: Image.network(
                          _getMockImageUrl(index),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: const Color(0xFFF5F3F3)),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEA),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.gold, width: 1.5),
                        ),
                        child: Text(
                          _getDiscountTag(voucher),
                          style: const TextStyle(
                            color: Color(0xFF735C00),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Chi tiết voucher
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      voucher.title,
                      style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    
                    // Dòng thông tin Hạn sử dụng và điều kiện cơ bản
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          'Hạn sử dụng: ${_formatDate(voucher.validTo)}',
                          style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          'Đơn tối thiểu: ${voucher.minOrderValue > 0 ? "${voucher.minOrderValue.toInt()}đ" : "Không giới hạn"}',
                          style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFFE4E2E2)),
                    const SizedBox(height: 12),
                    
                    Text(
                      'Điều kiện & Điều khoản áp dụng:',
                      style: AppTextStyles.bodyM.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      voucher.description ?? 'Áp dụng tại tất cả các chi nhánh của nhà hàng. Vui lòng đưa mã voucher cho nhân viên trước khi thực hiện thanh toán.',
                      style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    
                    // Khối báo lỗi điều kiện đổi nếu có
                    if (infoLabel != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFECEB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200, width: 1),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 16, color: Colors.red.shade700),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                infoLabel,
                                style: TextStyle(color: Colors.red.shade700, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    
                    // Nút xác nhận đổi voucher lớn ở đáy sheet
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: canRedeem
                            ? () {
                                Navigator.of(bottomSheetContext).pop();
                                _showConfirmRedeemDialog(context, voucher);
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canRedeem ? AppColors.gold : Colors.grey.shade300,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade200,
                          disabledForegroundColor: Colors.grey.shade500,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          canRedeem ? 'Đổi ưu đãi ngay (${voucher.pointCost} điểm)' : 'Chưa đủ điều kiện đổi',
                          style: AppTextStyles.button.copyWith(
                            color: canRedeem ? Colors.white : Colors.grey.shade500,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RewardsBloc, RewardsState>(
      buildWhen: (previous, current) =>
          previous.rewardsStatus != current.rewardsStatus ||
          previous.vouchers != current.vouchers ||
          previous.currentPoints != current.currentPoints,
      builder: (context, state) {
        if (state.rewardsStatus == RewardsStatus.loading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.gold),
          );
        } else if (state.rewardsStatus == RewardsStatus.loaded) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
            children: [
              // 1. Points Balance Card
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFED65B).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.gold,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ĐIỂM TÍCH LŨY HIỆN TẠI',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.gold,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B1C1C),
                            ),
                            children: [
                              TextSpan(text: '${state.currentPoints} '),
                              const TextSpan(
                                text: 'Điểm',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.stars,
                        color: AppColors.gold,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                'Ưu đãi đặc quyền',
                style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // 2. Bento Voucher list
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.vouchers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 20),
                itemBuilder: (context, index) {
                  final voucher = state.vouchers[index];

                  final bool canRedeem = voucher.canRedeem ?? true;
                  final bool isTierEligible = voucher.isTierEligible ?? true;
                  final bool hasEnoughPoints = voucher.hasEnoughPoints ?? true;

                  String? infoLabel;
                  if (!isTierEligible) {
                    if (voucher.applicableTiers != null &&
                        voucher.applicableTiers!.isNotEmpty) {
                      final tierNames = voucher.applicableTiers!
                          .map((tier) =>
                              tier['tier_name']?.toString() ??
                              tier['name']?.toString() ??
                              '')
                          .where((name) => name.isNotEmpty)
                          .toList();
                      infoLabel = 'Chỉ dành cho thành viên hạng ${tierNames.join(', ')}';
                    } else {
                      final tierName =
                          voucher.requiredTier?['name'] ??
                          voucher.requiredTier?['tier_name'] ??
                          'hạng cao hơn';
                      infoLabel = 'Chỉ dành cho thành viên hạng $tierName';
                    }
                  } else if (!hasEnoughPoints) {
                    final pointsNeeded = voucher.pointsNeededToRedeem ?? 0;
                    infoLabel = 'Cần thêm $pointsNeeded điểm';
                  }

                  return GestureDetector(
                    onTap: () {
                      _showVoucherDetailsBottomSheet(
                        context: context,
                        voucher: voucher,
                        index: index,
                        canRedeem: canRedeem,
                        isTierEligible: isTierEligible,
                        hasEnoughPoints: hasEnoughPoints,
                        infoLabel: infoLabel,
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE4E2E2)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Cover Image
                          SizedBox(
                            height: 150,
                            width: double.infinity,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Image.network(
                                    _getMockImageUrl(index),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        Container(color: const Color(0xFFF5F3F3)),
                                  ),
                                ),
                                // Floating tag (Thiết kế giống card tổng điểm, không bị chìm)
                                Positioned(
                                  top: 12,
                                  left: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFFBEA), // Kem đặc giống card tổng điểm
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.gold,
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.12),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      _getDiscountTag(voucher),
                                      style: const TextStyle(
                                        color: Color(0xFF735C00), // Vàng tối rõ ràng
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Details
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  voucher.title,
                                  style: AppTextStyles.h3.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  voucher.description ??
                                      'Áp dụng tại tất cả các chi nhánh của nhà hàng.',
                                  style: AppTextStyles.bodyS.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.stars,
                                          color: AppColors.gold,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${voucher.pointCost} Điểm',
                                          style: AppTextStyles.bodyM.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton(
                                      onPressed: canRedeem
                                          ? () => _showConfirmRedeemDialog(
                                              context,
                                              voucher,
                                            )
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: canRedeem
                                            ? AppColors.gold.withOpacity(0.08)
                                            : Colors.grey.shade200,
                                        foregroundColor: canRedeem
                                            ? AppColors.gold
                                            : Colors.grey.shade500,
                                        elevation: 0,
                                        side: BorderSide(
                                          color: canRedeem
                                              ? AppColors.gold
                                              : Colors.transparent,
                                          width: 1.5,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            100,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 10,
                                        ),
                                      ),
                                      child: const Text(
                                        'Đổi ngay',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (infoLabel != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    infoLabel,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        } else if (state.rewardsStatus == RewardsStatus.error) {
          return Center(child: Text(state.rewardsErrorMessage ?? 'Đã xảy ra lỗi'));
        }
        return const SizedBox();
      },
    );
  }
}

class MyVouchersTab extends StatefulWidget {
  const MyVouchersTab({super.key});

  @override
  State<MyVouchersTab> createState() => _MyVouchersTabState();
}

class _MyVouchersTabState extends State<MyVouchersTab>
    with AutomaticKeepAliveClientMixin {
  String _selectedStatus = 'AVAILABLE';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    context.read<RewardsBloc>().add(FetchMyVouchers(_selectedStatus));
  }

  void _onStatusChanged(String status) {
    setState(() {
      _selectedStatus = status;
    });
    context.read<RewardsBloc>().add(FetchMyVouchers(status));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        // Status filter buttons
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildFilterButton('AVAILABLE', 'Đang sở hữu'),
              _buildFilterButton('USED', 'Đã dùng'),
              _buildFilterButton('EXPIRED', 'Hết hạn'),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<RewardsBloc, RewardsState>(
            buildWhen: (previous, current) =>
                previous.myVouchersStatus != current.myVouchersStatus ||
                previous.myVouchers != current.myVouchers,
            builder: (context, state) {
              if (state.myVouchersStatus == MyVouchersStatus.loading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.gold),
                );
              } else if (state.myVouchersStatus == MyVouchersStatus.loaded) {
                final myVouchers = state.myVouchers;
                if (myVouchers.isEmpty) {
                  return _buildEmptyState();
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: myVouchers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final memberVoucher = myVouchers[index];
                    return _buildVoucherCard(memberVoucher);
                  },
                );
              } else if (state.myVouchersStatus == MyVouchersStatus.error) {
                return Center(
                  child: Text(
                    state.myVouchersErrorMessage ?? 'Đã xảy ra lỗi',
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterButton(String status, String text) {
    final isSelected = _selectedStatus == status;
    return GestureDetector(
      onTap: () => _onStatusChanged(status),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.gold.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.gold
                : const Color(0xFFE4E2E2),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? AppColors.gold : Colors.grey.shade600,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFE4E2E2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.confirmation_number_outlined,
              size: 40,
              color: Color(0xFF747878),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Kho voucher trống',
            style: TextStyle(
              color: Color(0xFF1B1C1C),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              'Bạn chưa sở hữu voucher nào ở bộ lọc này.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF444748), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  void _showVoucherDetailSheet(
    BuildContext context,
    MemberVoucher memberVoucher,
  ) {
    final voucherInfo = memberVoucher.voucher;
    final title = voucherInfo?.title ?? 'Voucher đặc quyền';
    final description =
        voucherInfo?.description ?? 'Áp dụng khi thanh toán tại quầy.';
    final code = memberVoucher.code;
    final status = memberVoucher.status;
    final expiryDate = memberVoucher.expiryDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          padding: EdgeInsets.only(
            top: 16,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).padding.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pull bar indicator
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.grey300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.h3.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: status == 'AVAILABLE'
                      ? AppColors.gold.withOpacity(0.12)
                      : AppColors.grey200,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  status == 'AVAILABLE'
                      ? 'KHẢ DỤNG'
                      : status == 'USED'
                      ? 'ĐÃ DÙNG'
                      : 'HẾT HẠN',
                  style: AppTextStyles.caption.copyWith(
                    color: status == 'AVAILABLE'
                        ? AppColors.gold
                        : AppColors.grey500,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // QR Code container (Only if status is AVAILABLE)
              if (status == 'AVAILABLE') ...[
                Container(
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
                      // QR Code Widget
                      SizedBox(
                        width: 160,
                        height: 160,
                        child: BarcodeWidget(
                          barcode: Barcode.qrCode(),
                          data: code,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Code text
                      Text(
                        code,
                        style: AppTextStyles.bodyL.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Đưa mã QR này cho nhân viên để áp dụng ưu đãi',
                  style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary, fontSize: 11),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        status == 'USED'
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        size: 48,
                        color: AppColors.grey400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        status == 'USED'
                            ? 'Voucher này đã được sử dụng'
                            : 'Voucher này đã hết hạn',
                        style: AppTextStyles.bodyM.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),
              const Divider(color: AppColors.grey200, thickness: 1),
              const SizedBox(height: 16),

              // Description and Date
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chi tiết ưu đãi',
                      style: AppTextStyles.bodyM.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: AppTextStyles.bodyS.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    if (expiryDate != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Hạn sử dụng: ${expiryDate.day}/${expiryDate.month}/${expiryDate.year}',
                        style: AppTextStyles.bodyS.copyWith(
                          color: AppColors.gold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Close button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold.withOpacity(0.08),
                    foregroundColor: AppColors.gold,
                    side: const BorderSide(color: AppColors.gold, width: 1.5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Đóng',
                    style: AppTextStyles.button.copyWith(fontSize: 15, color: AppColors.gold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVoucherCard(MemberVoucher memberVoucher) {
    final voucherInfo = memberVoucher.voucher;
    final title = voucherInfo?.title ?? 'Voucher đặc quyền';
    final description =
        voucherInfo?.description ?? 'Giảm giá hóa đơn thanh toán';
    final code = memberVoucher.code;
    final expiryDate = memberVoucher.expiryDate;
    final status = memberVoucher.status;

    return GestureDetector(
      onTap: () => _showVoucherDetailSheet(context, memberVoucher),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: status == 'AVAILABLE'
              ? Border.all(color: AppColors.gold, width: 1.5) // Viền vàng toàn thẻ
              : Border.all(color: Colors.grey.shade300, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06), // Bóng đổ nhẹ 3D
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias, // Bo góc mượt mà
        child: Row(
          children: [
            // Left side of voucher (Thiết kế màu kem đặc, chữ vàng sẫm)
            Container(
              width: 95,
              decoration: BoxDecoration(
                color: status == 'AVAILABLE'
                    ? const Color(0xFFFFFBEA) // Kem đặc
                    : Colors.grey.shade200,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    color: status == 'AVAILABLE'
                        ? const Color(0xFF735C00) // Vàng sẫm cao cấp
                        : Colors.grey.shade500,
                    size: 26,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    status == 'AVAILABLE'
                        ? 'KHẢ DỤNG'
                        : status == 'USED'
                        ? 'ĐÃ DÙNG'
                        : 'HẾT HẠN',
                    style: TextStyle(
                      color: status == 'AVAILABLE'
                          ? const Color(0xFF735C00) // Vàng sẫm cao cấp
                          : Colors.grey.shade500,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            // Dotted Divider/Serrated line simulation
            CustomPaint(
              size: const Size(1, 110),
              painter: TicketSerratedPainter(),
            ),
            // Right side details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 10.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF1B1C1C),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: status == 'AVAILABLE' 
                                  ? const Color(0xFFFED65B).withOpacity(0.08) // Nền vàng nhạt
                                  : const Color(0xFFF5F3F3),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: status == 'AVAILABLE' 
                                    ? const Color(0xFF9E7E00).withOpacity(0.3) // Viền vàng nhẹ
                                    : const Color(0xFFE4E2E2),
                              ),
                            ),
                            child: Text(
                              code,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: status == 'AVAILABLE' 
                                    ? const Color(0xFF735C00) // Vàng sẫm cao cấp
                                    : Colors.grey.shade600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (expiryDate != null)
                          Text(
                            'HSD: ${expiryDate.day}/${expiryDate.month}/${expiryDate.year}',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TicketSerratedPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE4E2E2)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashHeight = 5.0;
    const dashSpace = 3.0;
    double startY = 0.0;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashHeight), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
