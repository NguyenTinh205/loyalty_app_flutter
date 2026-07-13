import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'booking_data.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/di/injection.dart';
import '../../../branches/domain/repositories/branch_repository.dart';
import '../../../branches/data/models/branch_model.dart';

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
  late TextEditingController _noteController;

  List<BranchModel> _branches = [];
  bool _isLoadingBranches = true;
  String? _branchError;

  // Pre-configured time slots
  final List<String> _morningSlots = ['10:30', '11:00', '11:30', '12:00', '12:30', '13:00'];
  final List<String> _eveningSlots = ['17:30', '18:00', '18:30', '19:00', '19:30', '20:00', '20:30'];

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.bookingData.specialRequests);
    // Generate dates: 14 days starting from today
    final today = DateTime.now();
    _dates = List.generate(14, (index) => today.add(Duration(days: index)));
    _loadBranches();
  }

  Future<void> _loadBranches() async {
    try {
      final branches = await sl<BranchRepository>().getBranches();
      if (mounted) {
        setState(() {
          _branches = branches;
          _isLoadingBranches = false;
        });
        if (widget.bookingData.branch == null && branches.isNotEmpty) {
          widget.onDataChanged(widget.bookingData.copyWith(branch: branches.first));
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _branchError = 'Không thể tải danh sách chi nhánh';
          _isLoadingBranches = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showBranchBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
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
              if (_isLoadingBranches)
                const Center(child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(color: AppColors.gold),
                ))
              else if (_branchError != null)
                Center(child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(_branchError!, style: const TextStyle(color: Colors.red)),
                ))
              else
                Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _branches.length,
                    itemBuilder: (context, index) {
                      final branch = _branches[index];
                      final isSelected = branch.name == widget.bookingData.branch?.name;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: isSelected ? AppColors.goldLight.withOpacity(0.15) : Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected ? AppColors.gold : const Color(0xFFE4E2E2),
                            width: 1.5,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: const Icon(
                            Icons.store_mall_directory_rounded,
                            color: AppColors.gold,
                            size: 32,
                          ),
                          title: Text(
                            branch.name,
                            style: AppTextStyles.bodyL.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? AppColors.gold : AppColors.textPrimary,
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
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.accent, // Đồng bộ màu vàng nhạt/kem
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.goldLight, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            color: AppColors.gold,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'CHI NHÁNH ĐÃ CHỌN',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                booking.branch?.name ?? 'Bấm để chọn chi nhánh',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                booking.branch?.address ?? 'Vui lòng chọn một cơ sở gần bạn nhất',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppColors.textSecondary,
                          size: 16,
                        ),
                      ],
                    ),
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
                        color: AppColors.gold,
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
                            color: isSelected
                                ? AppColors.goldLight.withOpacity(0.15)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppColors.gold : const Color(0xFFE4E2E2),
                              width: isSelected ? 2 : 1.5,
                            ),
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
                                      ? AppColors.gold
                                      : (isWeekend ? AppColors.error : AppColors.textSecondary),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                date.day.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? AppColors.gold : AppColors.textPrimary,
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
                              ? AppColors.grey100
                              : (isSelected
                                  ? AppColors.goldLight.withOpacity(0.15)
                                  : Colors.white),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDisabled
                                ? Colors.transparent
                                : (isSelected
                                    ? AppColors.gold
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
                                : (isSelected ? AppColors.gold : AppColors.textPrimary),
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
                  'SỐ LƯỢNG KHÁCH DỰ KIẾN',
                  style: AppTextStyles.bodyS.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Guest Counter card (Người lớn)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE4E2E2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person_rounded, color: AppColors.gold),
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
                          GestureDetector(
                            onTap: () {
                              _showNumberInputDialog(
                                context: context,
                                title: 'Số lượng người lớn',
                                initialValue: booking.adultCount,
                                minValue: 1,
                                maxValue: 20,
                                onConfirm: (val) {
                                  widget.onDataChanged(booking.copyWith(adultCount: val));
                                },
                              );
                            },
                            child: Container(
                              width: 32,
                              color: Colors.transparent,
                              child: Text(
                                booking.adultCount.toString().padLeft(2, '0'),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyL.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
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
                
                // Guest Counter card (Trẻ em)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE4E2E2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.child_care_rounded, color: AppColors.gold),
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
                          GestureDetector(
                            onTap: () {
                              _showNumberInputDialog(
                                context: context,
                                title: 'Số lượng trẻ em',
                                initialValue: booking.childCount,
                                minValue: 0,
                                maxValue: 10,
                                onConfirm: (val) {
                                  widget.onDataChanged(booking.copyWith(childCount: val));
                                },
                              );
                            },
                            child: Container(
                              width: 32,
                              color: Colors.transparent,
                              child: Text(
                                booking.childCount.toString().padLeft(2, '0'),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyL.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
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
                const SizedBox(height: 24),

                // 5. Special Requests / Note Section
                Text(
                  'GHI CHÚ / YÊU CẦU ĐẶC BIỆT',
                  style: AppTextStyles.bodyS.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),
                
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE4E2E2)),
                  ),
                  child: TextField(
                    maxLines: 3,
                    maxLength: 150,
                    controller: _noteController,
                    onChanged: (val) {
                      widget.onDataChanged(booking.copyWith(specialRequests: val));
                    },
                    decoration: InputDecoration(
                      hintText: 'Ví dụ: Bàn gần cửa sổ, không hút thuốc, có trẻ sơ sinh cần ghế ăn dặm...',
                      hintStyle: AppTextStyles.bodyS.copyWith(color: AppColors.grey500),
                      contentPadding: const EdgeInsets.all(16),
                      border: InputBorder.none,
                      counterStyle: AppTextStyles.caption.copyWith(color: AppColors.grey500),
                    ),
                    style: AppTextStyles.bodyM.copyWith(color: AppColors.textPrimary),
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
                          color: AppColors.textPrimary,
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
                      backgroundColor: const Color(0xFF1A1A1A),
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

  void _showNumberInputDialog({
    required BuildContext context,
    required String title,
    required int initialValue,
    required int minValue,
    required int maxValue,
    required ValueChanged<int> onConfirm,
  }) {
    final controller = TextEditingController(text: initialValue.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nhập số lượng từ $minValue đến $maxValue:', style: AppTextStyles.caption),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              cursorColor: const Color(0xFF1A1A1A),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1A1A1A)),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFFBF9F8),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF1A1A1A), width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE4E2E2)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(controller.text);
              if (val != null && val >= minValue && val <= maxValue) {
                onConfirm(val);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Vui lòng nhập số hợp lệ từ $minValue đến $maxValue'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A1A1A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Đồng ý'),
          ),
        ],
      ),
    );
  }
}
