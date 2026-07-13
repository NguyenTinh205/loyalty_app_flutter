import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../data/models/notification_model.dart';

class NotifyScreen extends StatefulWidget {
  const NotifyScreen({super.key});

  @override
  State<NotifyScreen> createState() => _NotifyScreenState();
}

class _NotifyScreenState extends State<NotifyScreen> {
  int _selectedChip = 0;
  final List<String> _chips = ['Tất cả', 'Chưa đọc'];

  List<NotificationModel> _notifications = [];
  bool _isLoading = true;
  bool _isMarkingAll = false;
  String? _errorMessage;

  late final NotificationRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = sl<NotificationRepository>();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _repo.getNotifications(limit: 50, offset: 0);
      setState(() {
        _notifications = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Tải thông báo thất bại';
        _isLoading = false;
      });
    }
  }

  Future<void> _markAsRead(NotificationModel n) async {
    if (n.isRead) return;
    // Optimistic update
    final idx = _notifications.indexWhere((x) => x.id == n.id);
    if (idx == -1) return;
    setState(() {
      _notifications[idx] = n.copyWith(isRead: true, readAt: DateTime.now());
    });
    try {
      await _repo.markAsRead(n.id);
    } catch (_) {
      // Rollback nếu lỗi
      setState(() {
        _notifications[idx] = n;
      });
    }
  }

  Future<void> _markAllAsRead() async {
    if (_unreadCount == 0) return;
    setState(() => _isMarkingAll = true);
    try {
      await _repo.markAllAsRead();
      setState(() {
        _notifications = _notifications
            .map((n) => n.copyWith(isRead: true, readAt: DateTime.now()))
            .toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Có lỗi xảy ra, vui lòng thử lại')),
        );
      }
    } finally {
      setState(() => _isMarkingAll = false);
    }
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  List<NotificationModel> get _filtered {
    if (_selectedChip == 1) return _notifications.where((n) => !n.isRead).toList();
    return _notifications;
  }

  String _getDateGroup(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final checkDate = DateTime(dt.year, dt.month, dt.day);
    if (checkDate == today) return 'Hôm nay';
    if (checkDate == yesterday) return 'Hôm qua';
    return DateFormat('dd/MM/yyyy').format(dt);
  }

  IconData _iconForType(String type) {
    switch (type.toUpperCase()) {
      case 'POINTS_EARNED':
        return Icons.stars_rounded;
      case 'POINTS_REDEEMED':
        return Icons.local_offer_rounded;
      case 'INVOICE':
        return Icons.receipt_long_rounded;
      case 'BOOKING':
        return Icons.table_restaurant_rounded;
      case 'PROMOTION':
        return Icons.celebration_rounded;
      case 'RANK_UP':
        return Icons.military_tech_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  String _labelForType(String type) {
    switch (type.toUpperCase()) {
      case 'POINTS_EARNED':
        return 'Tích điểm';
      case 'POINTS_REDEEMED':
        return 'Đổi điểm';
      case 'INVOICE':
        return 'Đơn hàng';
      case 'BOOKING':
        return 'Đặt bàn';
      case 'PROMOTION':
        return 'Ưu đãi';
      case 'RANK_UP':
        return 'Hạng thành viên';
      default:
        return 'Thông báo';
    }
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<NotificationModel>>{};
    for (final n in _filtered) {
      final key = _getDateGroup(n.createdAt);
      grouped.putIfAbsent(key, () => []).add(n);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Thông báo',
          style: TextStyle(
            color: Color(0xFF1B1C1C),
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          if (_unreadCount > 0)
            _isMarkingAll
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF735C00),
                      ),
                    ),
                  )
                : TextButton(
                    onPressed: _markAllAsRead,
                    child: const Text(
                      'Đọc tất cả',
                      style: TextStyle(
                        color: Color(0xFF735C00),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF735C00)),
            onPressed: _loadNotifications,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE4E2E2), height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF735C00)))
          : _errorMessage != null
              ? _buildError()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Filter chips ──
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: List.generate(_chips.length, (i) {
                          final selected = _selectedChip == i;
                          final isUnread = i == 1;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedChip = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: selected ? const Color(0xFF735C00) : Colors.white,
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: selected ? const Color(0xFF735C00) : const Color(0xFFE4E2E2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    _chips[i],
                                    style: TextStyle(
                                      color: selected ? Colors.white : const Color(0xFF444748),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (isUnread && _unreadCount > 0) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? Colors.white.withValues(alpha: 0.3)
                                            : const Color(0xFF735C00).withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(100),
                                      ),
                                      child: Text(
                                        '$_unreadCount',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: selected ? Colors.white : const Color(0xFF735C00),
                                        ),
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    // ── Danh sách thông báo ──
                    Expanded(
                      child: grouped.isEmpty
                          ? _buildEmpty()
                          : RefreshIndicator(
                              color: const Color(0xFF735C00),
                              onRefresh: _loadNotifications,
                              child: ListView(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                children: [
                                  for (final group in grouped.entries) ...[
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4, bottom: 10, left: 2),
                                      child: Text(
                                        group.key.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF747878),
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ),
                                    for (final n in group.value) _buildNotifyItem(n),
                                    const SizedBox(height: 8),
                                  ],
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_off_rounded, size: 40, color: Colors.red),
            ),
            const SizedBox(height: 16),
            const Text(
              'Không thể tải thông báo',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B1C1C)),
            ),
            const SizedBox(height: 6),
            Text(
              _errorMessage ?? '',
              style: const TextStyle(fontSize: 13, color: Color(0xFF747878)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadNotifications,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF735C00),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF735C00).withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_none_rounded, size: 48, color: Color(0xFF735C00)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Không có thông báo',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B1C1C)),
          ),
          const SizedBox(height: 6),
          Text(
            _selectedChip == 1 ? 'Bạn đã đọc hết thông báo rồi!' : 'Bạn chưa có thông báo nào.',
            style: const TextStyle(fontSize: 13, color: Color(0xFF747878)),
          ),
        ],
      ),
    );
  }

  Widget _buildNotifyItem(NotificationModel n) {
    final unread = !n.isRead;
    return GestureDetector(
      onTap: () => _markAsRead(n),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: unread ? const Color(0xFFFFF8E1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: unread ? const Color(0xFFD4AF37).withValues(alpha: 0.4) : const Color(0xFFE4E2E2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: unread ? 0.04 : 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon với badge chưa đọc
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: unread
                        ? const Color(0xFF735C00).withValues(alpha: 0.12)
                        : const Color(0xFF735C00).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _iconForType(n.type),
                    color: const Color(0xFF735C00),
                    size: 20,
                  ),
                ),
                if (unread)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.title,
                    style: TextStyle(
                      fontWeight: unread ? FontWeight.bold : FontWeight.w600,
                      fontSize: 14,
                      color: const Color(0xFF1B1C1C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    n.body,
                    style: const TextStyle(
                      color: Color(0xFF444748),
                      fontSize: 12,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFED65B).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          _labelForType(n.type),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF735C00),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('HH:mm').format(n.createdAt),
                        style: const TextStyle(color: Color(0xFF747878), fontSize: 11),
                      ),
                      if (unread) ...[
                        const SizedBox(width: 8),
                        const Text(
                          '• Chưa đọc',
                          style: TextStyle(
                            color: Color(0xFF735C00),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ]
                    ],
                  ),
                ],
              ),
            ),

            // Arrow icon
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              color: unread ? const Color(0xFF735C00) : const Color(0xFFBDBDBD),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
