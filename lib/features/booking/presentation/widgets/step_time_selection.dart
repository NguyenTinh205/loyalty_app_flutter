import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'booking_data.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class StepTimeSelection extends StatefulWidget {
  final BookingData bookingData;
  final ValueChanged<BookingData> onDataChanged;
  final VoidCallback onNext;

  const StepTimeSelection({
    super.key,
    required this.bookingData,
    required this.onDataChanged,
    required this.onNext,
  });

  @override
  State<StepTimeSelection> createState() => _StepTimeSelectionState();
}

class _StepTimeSelectionState extends State<StepTimeSelection> {
  late List<DateTime> _dates;
  final ScrollController _scrollController = ScrollController();

  // Pre-configured time slots
  final List<String> _morningSlots = ['10:30', '11:00', '11:30', '12:00', '12:30', '13:00'];
  final List<String> _eveningSlots = ['17:30', '18:00', '18:30', '19:00', '19:30', '20:00', '20:30'];

  @override
  void initState() {
    super.initState();
    // Generate dates: 14 days starting from today
    final today = DateTime.now();
    _dates = List.generate(14, (index) => today.add(Duration(days: index)));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showBranchBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFBF9F8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chọn chi nhánh',
                style: AppTextStyles.h2.copyWith(color: const Color(0xFF000000)),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: mockBranches.length,
                  itemBuilder: (context, index) {
                    final branch = mockBranches[index];
                    final isSelected = branch.name == widget.bookingData.branch.name;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: isSelected ? const Color(0xFFFED65B).withOpacity(0.08) : Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF735C00) : const Color(0xFFE4E2E2),
                          width: 1.5,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            branch.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey[200],
                              child: const Icon(Icons.store, color: Color(0xFF735C00)),
                            ),
                          ),
                        ),
                        title: Text(
                          branch.name,
                          style: AppTextStyles.bodyL.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? const Color(0xFF735C00) : AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          branch.address,
                          style: AppTextStyles.bodyS,
                        ),
                        onTap: () {
                          widget.onDataChanged(
                            widget.bookingData.copyWith(branch: branch),
                          );
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getDayOfWeekName(DateTime date) {
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month && date.year == now.year) {
      return 'Hôm nay';
    }
    
    final formatter = DateFormat('E', 'vi');
    String formatted = formatter.format(date);
    // Convert to common Vietnamese abbreviations
    switch (formatted.toLowerCase()) {
      case 'mon': return 'T2';
      case 'tue': return 'T3';
      case 'wed': return 'T4';
      case 'thu': return 'T5';
      case 'fri': return 'T6';
      case 'sat': return 'T7';
      case 'sun': return 'CN';
      default: return formatted;
    }
  }

  bool _isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.bookingData;
    final activeSlots = booking.isEvening ? _eveningSlots : _morningSlots;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Hero Branch Context
                GestureDetector(
                  onTap: () => _showBranchBottomSheet(context),
                  child: Container(
                    height: 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Image banner
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              booking.branch.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: const Color(0xFFF5F3F3),
                                child: const Icon(
                                  Icons.restaurant,
                                  size: 48,
                                  color: Color(0xFF735C00),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Dark overlay
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withOpacity(0.8),
                                  Colors.transparent,
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                            ),
                          ),
                        ),
                        // Text Labels
                        Positioned(
                          left: 16,
                          bottom: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'GRAND BUFFET',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFFED65B),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      booking.branch.name,
                                      style: AppTextStyles.h3.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down_circle_outlined,
                                    color: Colors.white70,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Branch Address Subtitle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFF735C00),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          booking.branch.address,
                          style: AppTextStyles.bodyS.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Date Selection Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CHỌN NGÀY',
                      style: AppTextStyles.bodyS.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      DateFormat('MMMM, yyyy', 'vi').format(booking.date),
                      style: AppTextStyles.bodyS.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF735C00),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Date picker slider
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    itemCount: _dates.length,
                    itemBuilder: (context, index) {
                      final date = _dates[index];
                      final isSelected = _isSameDate(date, booking.date);
                      final isWeekend = date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;

                      return GestureDetector(
                        onTap: () {
                          widget.onDataChanged(booking.copyWith(date: date));
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 64,
                          margin: const EdgeInsets.only(right: 10, bottom: 4),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF000000) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? Colors.transparent : const Color(0xFFE4E2E2),
                              width: 1.5,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF000000).withOpacity(0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    )
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _getDayOfWeekName(date),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white.withOpacity(0.8)
                                      : (isWeekend ? AppColors.error : AppColors.textSecondary),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                date.day.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Time Selection Section
                Text(
                  'THỜI GIAN',
                  style: AppTextStyles.bodyS.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Session switcher tabs
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F3F3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            widget.onDataChanged(
                              booking.copyWith(
                                isEvening: false,
                                timeSlot: _morningSlots.first,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: !booking.isEvening ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: !booking.isEvening
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.03),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Sáng / Trưa',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: !booking.isEvening ? const Color(0xFF000000) : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            widget.onDataChanged(
                              booking.copyWith(
                                isEvening: true,
                                timeSlot: _eveningSlots.first,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: booking.isEvening ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: booking.isEvening
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.03),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Chiều / Tối',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: booking.isEvening ? const Color(0xFF000000) : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Specific hour slots grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.2,
                  ),
                  itemCount: activeSlots.length,
                  itemBuilder: (context, index) {
                    final slot = activeSlots[index];
                    final isSelected = booking.timeSlot == slot;
                    
                    // Demo purpose: disable specific slot, like '13:00'
                    final isDisabled = slot == '13:00' || slot == '20:30';

                    return GestureDetector(
                      onTap: isDisabled
                          ? null
                          : () {
                              widget.onDataChanged(booking.copyWith(timeSlot: slot));
                            },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDisabled
                              ? const Color(0xFFF5F3F3)
                              : (isSelected
                                  ? const Color(0xFFFED65B).withOpacity(0.1)
                                  : Colors.white),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDisabled
                                ? Colors.transparent
                                : (isSelected
                                    ? const Color(0xFF735C00)
                                    : const Color(0xFFE4E2E2)),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          slot,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isDisabled
                                ? Colors.grey[400]
                                : (isSelected ? const Color(0xFF735C00) : AppColors.textPrimary),
                            decoration: isDisabled ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // 4. Guest Count Section
                Text(
                  'SỐ LƯỢNG KHÁCH',
                  style: AppTextStyles.bodyS.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Adult Counter card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE4E2E2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person, color: Color(0xFF735C00)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Người lớn',
                              style: AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Từ 12 tuổi trở lên',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: booking.adultCount > 1
                                ? () {
                                    widget.onDataChanged(
                                      booking.copyWith(adultCount: booking.adultCount - 1),
                                    );
                                  }
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: const Color(0xFF000000),
                          ),
                          SizedBox(
                            width: 32,
                            child: Text(
                              booking.adultCount.toString().padLeft(2, '0'),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            onPressed: booking.adultCount < 20
                                ? () {
                                    widget.onDataChanged(
                                      booking.copyWith(adultCount: booking.adultCount + 1),
                                    );
                                  }
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: const Color(0xFF000000),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Child Counter card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE4E2E2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.child_care, color: Color(0xFF735C00)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trẻ em',
                              style: AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Dưới 12 tuổi',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: booking.childCount > 0
                                ? () {
                                    widget.onDataChanged(
                                      booking.copyWith(childCount: booking.childCount - 1),
                                    );
                                  }
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: const Color(0xFF000000),
                          ),
                          SizedBox(
                            width: 32,
                            child: Text(
                              booking.childCount.toString().padLeft(2, '0'),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            onPressed: booking.childCount < 10
                                ? () {
                                    widget.onDataChanged(
                                      booking.copyWith(childCount: booking.childCount + 1),
                                    );
                                  }
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: const Color(0xFF000000),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Suggestion chip
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFED65B).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Khuyến nghị: Bàn Vip trung tâm',
                      style: AppTextStyles.caption.copyWith(
                        color: const Color(0xFF745C00),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        
        // Sticky Booking Action Button Bar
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
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ngày dự kiến',
                        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${DateFormat('dd/MM', 'vi').format(booking.date)} - ${booking.timeSlot}',
                        style: AppTextStyles.bodyL.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF000000),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: widget.onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF000000),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          'TIẾP TỤC',
                          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 18),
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
}
