import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'booking_data.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class StepConfirmation extends StatefulWidget {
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
  State<StepConfirmation> createState() => _StepConfirmationState();
}

class _StepConfirmationState extends State<StepConfirmation> {
  final _formKey = GlobalKey<FormState>();
  bool _isEditingContact = false;

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _staffNoteController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.bookingData.contactName);
    _phoneController = TextEditingController(text: widget.bookingData.contactPhone);
    _emailController = TextEditingController(text: widget.bookingData.contactEmail);
    _staffNoteController = TextEditingController(text: widget.bookingData.specialRequests);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _staffNoteController.dispose();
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

  void _saveContact() {
    if (_formKey.currentState!.validate()) {
      widget.onDataChanged(
        widget.bookingData.copyWith(
          contactName: _nameController.text,
          contactPhone: _phoneController.text,
          contactEmail: _emailController.text,
          specialRequests: _staffNoteController.text,
        ),
      );
      setState(() {
        _isEditingContact = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.bookingData;
    final String formattedDate = DateFormat('EEEE, dd/MM', 'vi').format(booking.date);
    
    // Format guest count string
    final List<String> guestStrings = [];
    if (booking.adultCount > 0) guestStrings.add('${booking.adultCount} Người lớn');
    if (booking.childCount > 0) guestStrings.add('${booking.childCount} Trẻ em');
    final String guestsLabel = guestStrings.join(', ');

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Title
                  Text(
                    'Xác nhận đặt bàn',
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
                        SizedBox(
                          height: 120,
                          width: double.infinity,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Image.network(
                                  booking.branch.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(color: const Color(0xFFF5F3F3)),
                                ),
                              ),
                              Positioned.fill(
                                child: Container(
                                  color: Colors.black.withOpacity(0.55),
                                ),
                              ),
                              Positioned(
                                left: 16,
                                bottom: 16,
                                right: 16,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      booking.branch.name,
                                      style: AppTextStyles.h3.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      booking.branch.address,
                                      style: AppTextStyles.bodyS.copyWith(
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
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
                            crossAxisCount: 2,
                            childAspectRatio: 2.8,
                            crossAxisSpacing: 16,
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
                                booking.timeSlot,
                              ),
                              _buildSummaryGridItem(
                                Icons.groups_rounded,
                                'Khách',
                                guestsLabel,
                              ),
                              _buildSummaryGridItem(
                                Icons.chair_rounded,
                                'Khu vực',
                                _getAreaLabel(booking.selectedArea),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2. Contact Information Section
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Thông tin liên hệ',
                              style: AppTextStyles.bodyL.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (!_isEditingContact)
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _isEditingContact = true;
                                  });
                                },
                                child: const Text(
                                  'Chỉnh sửa',
                                  style: TextStyle(color: Color(0xFF735C00)),
                                ),
                              )
                            else
                              TextButton(
                                onPressed: _saveContact,
                                child: const Text(
                                  'Lưu',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (!_isEditingContact) ...[
                          // Read-only contact presentation
                          Row(
                            children: [
                              Expanded(
                                child: _buildContactFieldView('Họ và Tên', booking.contactName),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildContactFieldView('Số điện thoại', booking.contactPhone),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildContactFieldView('Email', booking.contactEmail),
                        ] else ...[
                          // TextFields for editing
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Họ và Tên',
                              hintText: 'Nhập họ và tên của bạn',
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Vui lòng nhập họ tên';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Số điện thoại',
                              hintText: 'Nhập số điện thoại liên hệ',
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Vui lòng nhập số điện thoại';
                              if (val.length < 10) return 'Số điện thoại không hợp lệ';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              hintText: 'Nhập địa chỉ email',
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Vui lòng nhập email';
                              if (!val.contains('@')) return 'Email không hợp lệ';
                              return null;
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 3. Special Requests Note Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBF9F8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE4E2E2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ghi chú bổ sung',
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF735C00),
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (booking.specialRequests.trim().isEmpty)
                          Text(
                            '"Không có ghi chú nào."',
                            style: AppTextStyles.bodyM.copyWith(
                              fontStyle: FontStyle.italic,
                              color: AppColors.textSecondary,
                            ),
                          )
                        else
                          Text(
                            '"${booking.specialRequests}"',
                            style: AppTextStyles.bodyM.copyWith(
                              fontStyle: FontStyle.italic,
                              color: AppColors.textPrimary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 4. Policy Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3F3),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE4E2E2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Color(0xFF735C00),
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
                          'Thời gian chờ:',
                          'Bàn của bạn sẽ được giữ trong tối đa 15 phút so với giờ đặt.',
                        ),
                        const SizedBox(height: 12),
                        _buildPolicyItem(
                          Icons.cancel_outlined,
                          'Hủy đặt bàn:',
                          'Vui lòng thông báo ít nhất 2 tiếng trước giờ hẹn để thay đổi hoặc hủy.',
                        ),
                        const SizedBox(height: 12),
                        _buildPolicyItem(
                          Icons.assignment_turned_in_outlined,
                          'Xác nhận:',
                          'Bằng việc xác nhận, bạn đồng ý với các điều khoản dịch vụ của Grand Buffet.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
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
                    onPressed: _isEditingContact
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              widget.onConfirm();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF000000),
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
            color: const Color(0xFFFED65B).withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF735C00),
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
