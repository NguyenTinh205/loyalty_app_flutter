import 'package:flutter/material.dart';
import 'booking_data.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class StepSeatSelection extends StatefulWidget {
  final BookingData bookingData;
  final ValueChanged<BookingData> onDataChanged;
  final VoidCallback onNext;

  const StepSeatSelection({
    super.key,
    required this.bookingData,
    required this.onDataChanged,
    required this.onNext,
  });

  @override
  State<StepSeatSelection> createState() => _StepSeatSelectionState();
}

class _StepSeatSelectionState extends State<StepSeatSelection> {
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.bookingData.specialRequests);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Widget _buildAreaCard({
    required String id,
    required String title,
    required String capacity,
    required String description,
    required String imageUrl,
    bool isPremium = false,
  }) {
    final isSelected = widget.bookingData.selectedArea == id;

    return AnimatedScale(
      scale: isSelected ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: GestureDetector(
        onTap: () {
          widget.onDataChanged(
            widget.bookingData.copyWith(selectedArea: id),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFED65B).withOpacity(0.05) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFF735C00) : const Color(0xFFE4E2E2), // Gold border for selected
              width: isSelected ? 2.0 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isSelected ? 0.08 : 0.03),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image header
              SizedBox(
                height: 140,
                width: double.infinity,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF5F3F3),
                          child: const Icon(Icons.chair, size: 48, color: Color(0xFF735C00)),
                        ),
                      ),
                    ),
                    if (isPremium)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFED65B),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'PREMIUM',
                            style: AppTextStyles.caption.copyWith(
                              color: const Color(0xFF745C00),
                              fontWeight: FontWeight.bold,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.h3.copyWith(
                            color: isSelected ? const Color(0xFF735C00) : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF735C00),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.groups_rounded,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          capacity,
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: AppTextStyles.bodyS.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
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
    final booking = widget.bookingData;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  'Khu vực bàn',
                  style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Vui lòng chọn không gian thưởng thức ẩm thực phù hợp với nhu cầu của bạn.',
                  style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),

                // Area choices bento grid/list
                _buildAreaCard(
                  id: 'vip',
                  title: 'VIP Lounge',
                  capacity: '2 - 8 người',
                  description: 'Không gian yên tĩnh, sang trọng tuyệt đối cho các buổi tiếp khách quan trọng hoặc tiệc gia đình riêng tư.',
                  imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDzuc5Z5QDMpHGhZeAUgk746QjOmcjGGlvK7ZylTv6nSTvwZ2nqoOxpAlnitX0c7jPfCrBW_mAJgA9sQ1ol70Dwc2iu-PiJrudEr3T-7mGSx-tzZ1gr5O46EOTCAP3WbCfIqUs7uAY7uI33exnAJOLRxPNE3DOSJN4HCiLetTm61u3Fk2ly153oDBy4W6EEBRlt4zeddKgCSlFz6Jf4Mws_l_jBevHgk_KcXIJ_GsklcxbqjTpw6Y8Hs9K3jZQKFGI3bP42fcJ75FJ5',
                  isPremium: true,
                ),
                _buildAreaCard(
                  id: 'window',
                  title: 'Cạnh cửa sổ',
                  capacity: '2 - 4 người',
                  description: 'Tầm nhìn tuyệt đẹp hướng ra công viên trung tâm. Phù hợp cho các cặp đôi hoặc nhóm nhỏ yêu thích ánh sáng tự nhiên.',
                  imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBX-LCCmy875xUtEl6WbvbexoVQkXrliPIMlWly-_pbyIBA1aWPdBaL4Lt6LgaJ_gfAw_PXxwJntSm00E-IGDlwWfLHGqBlHqcPEuNrhYQSGpfepp07Vv2ghYuM-cAAXz4KnxftGqD0OmVRNovHzkePYkQc7B0kEVeHMddt0pu2gsx4_FNUOKaqANidS-KDOxclQMSLpfkmrSBMCuYlgakuKA0BJ8X-wz8wTAuAXDtkDS0qvTYQrpPIYNIngWUDsCnexhFJ4BSGlilz',
                ),
                _buildAreaCard(
                  id: 'main',
                  title: 'Sảnh chính',
                  capacity: '2 - 20 người',
                  description: 'Không khí nhộn nhịp, gần khu vực quầy buffet chính. Lý tưởng cho các bữa tiệc đông người và trải nghiệm ẩm thực đa dạng.',
                  imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCfaPg6VMpyWiM0ab7DT4tWiUfZs5U7jL2eTQuaMUVQn-_16eG0kv9Ir6xhDtl11F4qb3pp3jyZHd0Pq1-qSoNXvRTT0zSjP8USIMXXdmdn2qAPD1mP9ptqbtq0OBOTwsQUn53jITeUycNnP9tDcIQDdqBC62gIg2yVXpDuk1H7LRsxtGGKgRkTrWb49OIdU4reZGpunF2T3r310GPofqt0vL3sbTX75ioBnPl5vMnHG4B4JBbM6ECLkr7aOyMWjP9GGP1WGLbc8kE_',
                ),

                const SizedBox(height: 16),

                // Special request notes text field
                Text(
                  'Ghi chú thêm',
                  style: AppTextStyles.bodyL.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  onChanged: (val) {
                    widget.onDataChanged(
                      booking.copyWith(specialRequests: val),
                    );
                  },
                  decoration: const InputDecoration(
                    hintText: 'Ví dụ: Trang trí bàn tiệc sinh nhật, có trẻ nhỏ cần ghế riêng, dị ứng hải sản...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Chúng tôi sẽ cố gắng hết sức để đáp ứng các yêu cầu đặc biệt của bạn.',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),

        // Sticky Footer CTA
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
                        'Đang đặt cho',
                        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${booking.timeSlot} - ${booking.selectedArea == 'vip' ? 'Vip Lounge' : booking.selectedArea == 'window' ? 'Cạnh cửa sổ' : 'Sảnh chính'}',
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
                    onPressed: booking.selectedArea == null ? null : widget.onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF000000),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'TIẾP TỤC',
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
}
