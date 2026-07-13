import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'booking_data.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class StepConfirmation extends StatelessWidget {
  final BookingData bookingData;
  final ValueChanged<BookingData> onDataChanged;
  final VoidCallback onConfirm;

  const StepConfirmation({
    super.key,
    required this.bookingData,
    required this.onDataChanged,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final String formattedDate = DateFormat('EEEE, dd/MM/yyyy', 'vi').format(bookingData.date);
    final totalGuests = bookingData.adultCount + bookingData.childCount;
    final String guestsLabel = bookingData.childCount > 0
        ? '$totalGuests khách\n(${bookingData.adultCount} NL, ${bookingData.childCount} TE)'
        : '$totalGuests Người lớn';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Title
                Text(
                  'Xác nhận thông tin đặt bàn',
                  style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // 1. Summary Card
                Card(
                  clipBehavior: Clip.antiAlias,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE4E2E2)),
                  ),
                  child: Column(
                    children: [
                      // Image banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          border: Border(bottom: BorderSide(color: AppColors.goldLight, width: 1.5)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.store_mall_directory_rounded,
                                  color: AppColors.gold,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'CHI NHÁNH ĐÃ CHỌN',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              bookingData.branch?.name ?? 'Chưa chọn chi nhánh',
                              style: AppTextStyles.h3.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bookingData.branch?.address ?? '',
                              style: AppTextStyles.bodyS.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Specs Grid
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          childAspectRatio: 1.8,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          children: [
                            _buildSummaryGridItem(
                              Icons.calendar_today_rounded,
                              'Ngày',
                              formattedDate,
                            ),
                            _buildSummaryGridItem(
                              Icons.schedule_rounded,
                              'Giờ',
                              bookingData.timeSlot,
                            ),
                            _buildSummaryGridItem(
                              Icons.groups_rounded,
                              'Số khách',
                              guestsLabel,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Contact Information Section (Read-only representation)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE4E2E2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Thông tin liên hệ',
                        style: AppTextStyles.bodyL.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildContactFieldView('Họ và Tên', bookingData.contactName),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildContactFieldView('Số điện thoại', bookingData.contactPhone),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (bookingData.specialRequests.trim().isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE4E2E2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Yêu cầu đặc biệt / Ghi chú',
                          style: AppTextStyles.bodyL.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          bookingData.specialRequests.trim(),
                          style: AppTextStyles.bodyM.copyWith(
                            color: AppColors.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // 3. Policy Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.goldLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: AppColors.gold,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Chính sách nhà hàng',
                            style: AppTextStyles.bodyL.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildPolicyItem(
                        Icons.timer_outlined,
                        'Thời gian giữ bàn:',
                        'Bàn đặt của bạn sẽ được giữ tối đa 15 phút.',
                      ),
                      const SizedBox(height: 12),
                      _buildPolicyItem(
                        Icons.cancel_outlined,
                        'Hủy đặt bàn:',
                        'Vui lòng thông báo trước ít nhất 2 tiếng nếu có thay đổi.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
        
        // Sticky Footer
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Colors.grey[200]!),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Phí đặt chỗ',
                      style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
                    ),
                    Text(
                      'Miễn phí',
                      style: AppTextStyles.h3.copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A1A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'XÁC NHẬN ĐẶT BÀN',
                      style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryGridItem(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.goldLight.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.gold,
            size: 16,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: AppTextStyles.caption.copyWith(fontSize: 10),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyS.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactFieldView(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF9F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E2E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTextStyles.caption.copyWith(fontSize: 9, letterSpacing: 0.5),
          ),
          const SizedBox(height: 2),
          Text(
            value.isEmpty ? 'Chưa điền' : value,
            style: AppTextStyles.bodyM.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyItem(IconData icon, String boldPrefix, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppColors.textSecondary,
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
              children: [
                TextSpan(
                  text: '$boldPrefix ',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(text: description),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
