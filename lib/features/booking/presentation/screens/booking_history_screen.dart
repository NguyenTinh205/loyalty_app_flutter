import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/theme/app_text_styles.dart';
import 'package:loyalty_app/core/di/injection.dart';
import '../../domain/repositories/booking_repository.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final BookingRepository _repository = sl<BookingRepository>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Lịch sử đặt bàn',
          style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.gold,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: AppTextStyles.bodyS.copyWith(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Tất cả'),
            Tab(text: 'Chờ duyệt'),
            Tab(text: 'Đã nhận'),
            Tab(text: 'Đã hủy'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildReservationList(null),
          _buildReservationList('PENDING'),
          _buildReservationList('CONFIRMED'),
          _buildReservationList('CANCELLED'),
        ],
      ),
    );
  }

  Widget _buildReservationList(String? status) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _repository.getReservations(status: status),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.gold),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Lỗi khi tải danh sách: ${snapshot.error}',
                    style: AppTextStyles.bodyM,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        final reservations = List<Map<String, dynamic>>.from(snapshot.data ?? [])
          ..sort((a, b) {
            final aTime = DateTime.tryParse(a['updated_at']?.toString() ?? '') ?? DateTime.now();
            final bTime = DateTime.tryParse(b['updated_at']?.toString() ?? '') ?? DateTime.now();
            return bTime.compareTo(aTime);
          });
        if (reservations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_busy_rounded, color: AppColors.grey400, size: 64),
                const SizedBox(height: 16),
                Text(
                  'Không có lịch đặt bàn nào',
                  style: AppTextStyles.bodyL.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.gold,
          onRefresh: () async {
            setState(() {});
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final res = reservations[index];
              return _buildReservationCard(res);
            },
          ),
        );
      },
    );
  }

  Widget _buildReservationCard(Map<String, dynamic> res) {
    final status = res['status']?.toString().toUpperCase() ?? 'PENDING';
    final branchName = res['branch_name'] ?? 'Chi nhánh nhà hàng';
    final guestCount = res['guest_count'] ?? 0;
    final timeStr = res['reservation_time'] ?? '';
    final note = res['note'] ?? '';
    final cancelReason = res['cancel_reason']?.toString() ?? '';

    String formattedTime = timeStr;
    try {
      final parsedTime = DateTime.parse(timeStr).toLocal();
      formattedTime = DateFormat('HH:mm - EEEE, dd/MM/yyyy', 'vi').format(parsedTime);
    } catch (_) {}

    Color statusColor;
    String statusText;
    switch (status) {
      case 'CONFIRMED':
        statusColor = Colors.green;
        statusText = 'Đã duyệt';
        break;
      case 'CANCELLED':
        statusColor = Colors.redAccent;
        statusText = 'Đã hủy';
        break;
      default:
        statusColor = Colors.orange;
        statusText = 'Chờ duyệt';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    branchName,
                    style: AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24, thickness: 0.8),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, color: AppColors.gold, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    formattedTime,
                    style: AppTextStyles.bodyM,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.groups_rounded, color: AppColors.gold, size: 18),
                const SizedBox(width: 8),
                Text(
                  '$guestCount khách',
                  style: AppTextStyles.bodyM.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (note.isNotEmpty) ...[
              const Divider(height: 24, thickness: 0.8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.sticky_note_2_rounded, color: Colors.grey, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note,
                      style: AppTextStyles.bodyS.copyWith(
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (status == 'CANCELLED') ...[
              const Divider(height: 24, thickness: 0.8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, color: Colors.redAccent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      cancelReason == 'Khách hàng chủ động hủy đặt bàn'
                          ? 'Bạn đã chủ động hủy lịch đặt bàn này.'
                          : (cancelReason.isNotEmpty
                              ? 'Nhà hàng từ chối: $cancelReason'
                              : 'Lịch đặt bàn này đã bị hủy.'),
                      style: AppTextStyles.bodyS.copyWith(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (status == 'PENDING') ...[
              const Divider(height: 24, thickness: 0.8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    foregroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  onPressed: () => _confirmCancelReservation(res['id'] is int ? res['id'] : int.parse(res['id'].toString())),
                  child: const Text(
                    'Hủy đặt bàn',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancelReservation(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hủy đặt bàn',
          style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Bạn có chắc chắn muốn hủy yêu cầu đặt bàn này không?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy bỏ', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đồng ý', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final success = await _repository.cancelReservation(id);
        if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Đã hủy lịch đặt bàn thành công!'),
                backgroundColor: Colors.green,
              ),
            );
            setState(() {});
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Hủy lịch đặt bàn thất bại!'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
