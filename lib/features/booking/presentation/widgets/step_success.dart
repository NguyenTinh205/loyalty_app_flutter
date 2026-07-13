import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/di/injection.dart';
import 'booking_data.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class StepSuccess extends StatefulWidget {
  final BookingData bookingData;
  final VoidCallback onGoHome;

  const StepSuccess({
    super.key,
    required this.bookingData,
    required this.onGoHome,
  });

  @override
  State<StepSuccess> createState() => _StepSuccessState();
}

class _StepSuccessState extends State<StepSuccess> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  final String _ticketCode = '#RES-8821';

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.elasticOut,
      ),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String _getAreaLabel(String? id) {
    switch (id) {
      case 'vip': return 'VIP Lounge';
      case 'window': return 'Cạnh cửa sổ';
      case 'main': return 'Sảnh chính';
      default: return 'Chưa chọn';
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.bookingData;
    final String formattedDate = DateFormat('EEEE, dd MMMM, yyyy', 'vi').format(booking.date);
    
    final totalGuests = booking.adultCount + booking.childCount;
    final String guestsLabel = booking.childCount > 0
        ? '$totalGuests khách\n(${booking.adultCount} NL, ${booking.childCount} TE)'
        : '$totalGuests Người lớn';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Success Animation Check Circle
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFED65B),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFED65B).withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF1A1A1A),
                      size: 44,
                      weight: 700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Titles
                Text(
                  'Đặt bàn thành công',
                  style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Thành công! Chúng tôi đã sẵn sàng đón tiếp bạn.',
                  style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                // 2. Glassmorphic Reservation Ticket Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE4E2E2), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          border: Border(bottom: BorderSide(color: AppColors.goldLight, width: 1.5)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'EPICUREAN RESERVE',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.gold,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.gold,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _ticketCode,
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Details Area
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            // Location Row
                            _buildTicketDetailRow(
                              Icons.location_on_rounded,
                              'CHI NHÁNH',
                              booking.branch?.name ?? 'Chưa chọn',
                            ),
                            const Divider(height: 24, thickness: 0.8),
 
                            // Time Row
                            _buildTicketDetailRow(
                              Icons.calendar_today_rounded,
                              'THỜI GIAN',
                              '$formattedDate\n${booking.timeSlot} - ${_getEndTime(booking.timeSlot)}',
                            ),
                            const Divider(height: 24, thickness: 0.8),
 
                            // Guest Row
                            _buildTicketDetailRow(
                              Icons.groups_rounded,
                              'SỐ LƯỢNG KHÁCH',
                              guestsLabel,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // 3. Support hotline notes
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                      children: const [
                        TextSpan(text: 'Bạn sẽ nhận được email xác nhận trong vài phút nữa.\nCần hỗ trợ? '),
                        TextSpan(
                          text: 'Liên hệ hotline 1900 1234',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF735C00),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        
        // Buttons Footer
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Colors.grey[200]!),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // "Thêm vào lịch"
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      final prefs = sl<SharedPreferences>();
                      final reservationMap = {
                        'id': _ticketCode,
                        'branch_name': booking.branch?.name ?? '',
                        'branch_address': booking.branch?.address ?? '',
                        'time': booking.timeSlot,
                        'date': booking.date.toIso8601String(),
                        'guests': guestsLabel,
                      };
                      await prefs.setString('active_booking_popup', jsonEncode(reservationMap));
                      await prefs.setBool('booking_popup_collapsed', true);
                      await prefs.setBool('show_booking_popup', true);

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã thêm thông tin đặt bàn vào Lịch trình trên Màn hình chính!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFED65B),
                      foregroundColor: const Color(0xFF745C00),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.event_note_rounded, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'THÊM VÀO LỊCH',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                
                // "Về trang chủ"
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: widget.onGoHome,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE4E2E2), width: 1.5),
                      foregroundColor: const Color(0xFF1A1A1A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.home_outlined, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'VỀ TRANG CHỦ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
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

  Widget _buildTicketDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: const Color(0xFF735C00),
          size: 20,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 9,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: AppTextStyles.bodyM.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Calculate mock end time (+2 hours)
  String _getEndTime(String startTime) {
    try {
      final parts = startTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final endHour = (hour + 2) % 24;
      return '${endHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '21:00';
    }
  }
}
