import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../features/loyalty/domain/entities/voucher.dart';
import '../controller/rewards_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  // Helper to get mock image based on index/id
  String _getMockImageUrl(int index) {
    final images = [
      'https://images.unsplash.com/photo-1543353071-10c8ba85a904?q=80&w=600&auto=format&fit=crop', // Tomahawk Steak
      'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?q=80&w=600&auto=format&fit=crop', // Red Wine Reserve
      'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?q=80&w=600&auto=format&fit=crop', // Sashimi Platter
      'https://images.unsplash.com/photo-1554118811-1e0d58224f24?q=80&w=600&auto=format&fit=crop', // Cafe/Drinks
    ];
    return images[index % images.length];
  }

  // Helper to format discount tag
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
          body: TabBarView(
            children: [
              _buildRedeemTab(),
              _buildMyVouchersTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRedeemTab() {
    return BlocBuilder<RewardsBloc, RewardsState>(
      builder: (context, state) {
        if (state is RewardsLoading) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF735C00)));
        } else if (state is RewardsLoaded) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. Points Balance Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFFFED65B).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF735C00),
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
                            color: const Color(0xFF735C00),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B1C1C),
                            ),
                            children: [
                              TextSpan(text: '1,250 '),
                              TextSpan(
                                text: 'Điểm',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF735C00),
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
                        color: const Color(0xFF735C00).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.stars,
                        color: Color(0xFF735C00),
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

              // 2. Bento Voucher list/grid
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.vouchers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 20),
                itemBuilder: (context, index) {
                  final voucher = state.vouchers[index];
                  final isEven = index % 2 == 0;
                  
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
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
                                  errorBuilder: (_, __, ___) => Container(
                                    color: const Color(0xFFF5F3F3),
                                  ),
                                ),
                              ),
                              // Floating tag
                              Positioned(
                                top: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isEven ? Colors.black : const Color(0xFF735C00),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _getDiscountTag(voucher),
                                    style: const TextStyle(
                                      color: Colors.white,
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
                                style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                voucher.description ?? 'Áp dụng cho thực đơn Buffet tối cuối tuần tại chi nhánh trung tâm.',
                                style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.stars,
                                        color: Color(0xFF735C00),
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
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Đã đổi thành công voucher: ${voucher.title}!'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFED65B).withOpacity(0.08),
                                      foregroundColor: const Color(0xFF735C00),
                                      elevation: 0,
                                      side: const BorderSide(
                                        color: Color(0xFF735C00),
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(100),
                                      ),
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                    ),
                                    child: const Text(
                                      'Đổi ngay',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        } else if (state is RewardsError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildMyVouchersTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: Color(0xFFE4E2E2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.confirmation_number_outlined, 
              size: 48, 
              color: Color(0xFF747878),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Kho voucher đang trống',
            style: TextStyle(color: Color(0xFF1B1C1C), fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              'Đổi điểm để nhận những ưu đãi hấp dẫn ngay từ Epicurean Reserve!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF444748), fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
