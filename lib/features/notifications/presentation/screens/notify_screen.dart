import 'package:flutter/material.dart';

class NotifyScreen extends StatefulWidget {
  const NotifyScreen({super.key});

  @override
  State<NotifyScreen> createState() => _NotifyScreenState();
}

class _NotifyScreenState extends State<NotifyScreen> {
  int _selectedChip = 0;
  final List<String> _chips = ['Tất cả', 'Khuyến mãi', 'Đơn hàng', 'Cập nhật'];

  final List<_NotifData> _notifications = [
    _NotifData(
      icon: Icons.local_offer_rounded,
      title: 'Ưu đãi hôm nay: Giảm 50% khoai tây chiên',
      body: 'Nhận ngay ưu đãi đặc biệt chỉ trong hôm nay. Áp dụng cho tất cả các chi nhánh.',
      time: '2 phút trước',
      category: 'Khuyến mãi',
      hasUnread: true,
      dateGroup: 'Hôm nay',
    ),
    _NotifData(
      icon: Icons.receipt_long_rounded,
      title: 'Đơn hàng #RES-8821 đã xác nhận',
      body: 'Bàn đặt tại Grand Buffet - Quận 1 lúc 11:30 hôm nay đã được xác nhận.',
      time: '45 phút trước',
      category: 'Đơn hàng',
      hasUnread: true,
      dateGroup: 'Hôm nay',
    ),
    _NotifData(
      icon: Icons.stars_rounded,
      title: 'Bạn vừa tích được 120 điểm!',
      body: 'Điểm thưởng từ hóa đơn #INV-20240515 đã được cộng vào tài khoản.',
      time: '3 giờ trước',
      category: 'Cập nhật',
      dateGroup: 'Hôm nay',
    ),
    _NotifData(
      icon: Icons.emoji_events_rounded,
      title: 'Chúc mừng! Bạn đã thăng hạng Gold 🏆',
      body: 'Từ hôm nay bạn là thành viên Vàng và nhận được nhiều ưu đãi đặc quyền hơn.',
      time: '1 ngày trước',
      category: 'Cập nhật',
      dateGroup: 'Hôm qua',
    ),
    _NotifData(
      icon: Icons.local_offer_rounded,
      title: 'Combo cuối tuần - Tiết kiệm đến 30%',
      body: 'Dành riêng cho thành viên Gold và Platinum. Áp dụng thứ 7 & Chủ nhật.',
      time: '1 ngày trước',
      category: 'Khuyến mãi',
      dateGroup: 'Hôm qua',
    ),
  ];

  List<_NotifData> get _filtered {
    if (_selectedChip == 0) return _notifications;
    return _notifications.where((n) => n.category == _chips[_selectedChip]).toList();
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<_NotifData>>{};
    for (final n in _filtered) {
      grouped.putIfAbsent(n.dateGroup, () => []).add(n);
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
          TextButton(
            onPressed: () {
              setState(() {
                for (final n in _notifications) {
                  n.hasUnread = false;
                }
              });
            },
            child: const Text(
              'Đọc tất cả',
              style: TextStyle(
                color: Color(0xFF735C00),
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE4E2E2), height: 1),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Filter chips ──
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: List.generate(_chips.length, (i) {
                final selected = _selectedChip == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedChip = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF735C00)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFF735C00)
                            : const Color(0xFFE4E2E2),
                      ),
                    ),
                    child: Text(
                      _chips[i],
                      style: TextStyle(
                        color: selected ? Colors.white : const Color(0xFF444748),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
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
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final group in grouped.entries) ...[
                        // Group header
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
                        for (final n in group.value)
                          _buildNotifyItem(n),
                        const SizedBox(height: 8),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
          ),
        ],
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
              color: const Color(0xFF735C00).withOpacity(0.06),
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
          const Text(
            'Bạn đã xem hết thông báo rồi!',
            style: TextStyle(fontSize: 13, color: Color(0xFF747878)),
          ),
        ],
      ),
    );
  }

  Widget _buildNotifyItem(_NotifData n) {
    return GestureDetector(
      onTap: () => setState(() => n.hasUnread = false),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: n.hasUnread
              ? const Color(0xFFFED65B).withOpacity(0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: n.hasUnread
                ? const Color(0xFF9E7E00).withOpacity(0.2)
                : const Color(0xFFE4E2E2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF735C00).withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(n.icon, color: const Color(0xFF735C00), size: 20),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          n.title,
                          style: TextStyle(
                            fontWeight: n.hasUnread ? FontWeight.bold : FontWeight.w600,
                            fontSize: 14,
                            color: const Color(0xFF1B1C1C),
                          ),
                        ),
                      ),
                      if (n.hasUnread)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 8, top: 4),
                          decoration: const BoxDecoration(
                            color: Color(0xFF735C00),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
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
                          color: const Color(0xFFFED65B).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          n.category,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF735C00),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        n.time,
                        style: const TextStyle(
                          color: Color(0xFF747878),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifData {
  final IconData icon;
  final String title;
  final String body;
  final String time;
  final String category;
  final String dateGroup;
  bool hasUnread;

  _NotifData({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.category,
    required this.dateGroup,
    this.hasUnread = false,
  });
}
