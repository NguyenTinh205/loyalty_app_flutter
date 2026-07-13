import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import 'package:loyalty_app/features/auth/presentation/controller/auth_bloc.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F8), // bg-surface in HTML
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24), // px-margin-mobile pt-lg
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Title & Subtitle
              const Text(
                "Tiện ích",
                style: TextStyle(
                  fontSize: 24, // text-2xl
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B1C1C), // on-surface
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Quản lý tài khoản và hỗ trợ từ Grand Buffet",
                style: TextStyle(
                  fontSize: 14, // text-sm
                  color: Color(0xFF444748), // on-surface-variant
                ),
              ),
              const SizedBox(height: 32), // space-y-xl

              // Account Section
              _buildSectionTitle("Tài khoản"),
              _buildGroupedCard([
                _buildTile(
                  Icons.person,
                  "Thông tin cá nhân",
                  onTap: () => context.push('/profile'),
                ),
                _buildTile(
                  Icons.history,
                  "Lịch sử đơn hàng",
                  onTap: () => context.push('/history'),
                ),
                _buildTile(
                  Icons.event_note_rounded,
                  "Lịch sử đặt bàn",
                  onTap: () => context.push('/booking-history'),
                ),
                _buildTile(
                  Icons.storefront_rounded,
                  "Hệ thống cửa hàng",
                  onTap: () => context.push('/branches'),
                ),
                _buildTile(
                  Icons.credit_card,
                  "Phương thức thanh toán",
                  onTap: () => _showPaymentMethodsBottomSheet(context),
                ),
              ]),

              const SizedBox(height: 24),



              // Support Section
              _buildSectionTitle("Hỗ trợ & Liên hệ"),
              _buildGroupedCard([
                _buildTile(
                  Icons.help_center,
                  "Trung tâm trợ giúp",
                ),
                _buildTile(
                  Icons.policy,
                  "Điều khoản & Chính sách",
                ),
                _buildTile(
                  Icons.support_agent_rounded,
                  "Liên hệ Chăm sóc khách hàng",
                  onTap: () => _showContactSupportBottomSheet(context),
                ),
              ]),

              const SizedBox(height: 32),

              // Logout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    sl<AuthBloc>().add(LogoutRequested());
                    context.go('/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF000000), // primary (#000000)
                    foregroundColor: Colors.white, // on-primary
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 4,
                    shadowColor: Colors.black.withOpacity(0.15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12), // rounded-xl (12px)
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.logout,
                        size: 20,
                        color: Colors.white,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "ĐĂNG XUẤT",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5, // tracking-widest
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Footer
              Center(
                child: Column(
                  children: [
                    Text(
                      "Phiên bản 2.4.1 (Build 890)".toUpperCase(),
                      style: TextStyle(
                        color: const Color(0xFF444748).withOpacity(0.6),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "© 2024 Grand Buffet Vietnam",
                      style: TextStyle(
                        color: const Color(0xFF444748).withOpacity(0.6),
                        fontSize: 10,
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFF735C00), // secondary (#735C00)
          fontWeight: FontWeight.bold,
          fontSize: 10,
          letterSpacing: 2.0, // tracking-[0.2em]
        ),
      ),
    );
  }

  Widget _buildGroupedCard(List<Widget> children) {
    final List<Widget> itemsWithDividers = [];
    for (int i = 0; i < children.length; i++) {
      itemsWithDividers.add(children[i]);
      if (i < children.length - 1) {
        itemsWithDividers.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 1,
              color: const Color(0xFFC4C7C7).withOpacity(0.2), // outline-variant/20
            ),
          ),
        );
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white, // bg-surface-container-lowest
        borderRadius: BorderRadius.circular(12), // rounded-xl (12px)
        border: Border.all(
          color: const Color(0xFFC4C7C7).withOpacity(0.3), // border-outline-variant/30
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(children: itemsWithDividers),
      ),
    );
  }

  Widget _buildTile(
    IconData icon,
    String title, {
    String? trailingText,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), // p-md (16px)
        child: Row(
          children: [
            Icon(
              icon,
              size: 24, // text-[24px] / standard icon size
              color: const Color(0xFF000000), // text-primary
            ),
            const SizedBox(width: 16), // gap-md (16px)
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16, // text-body-md
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1B1C1C), // text-on-surface
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF444748), // text-on-surface-variant
                ),
              ),
              const SizedBox(width: 8),
            ],
            const Icon(
              Icons.chevron_right,
              size: 24,
              color: Color(0xFF747878), // text-outline
            ),
          ],
        ),
      ),
    );
  }

  void _showContactSupportBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.3,
          maxChildSize: 0.8,
          expand: false,
          builder: (context, scrollController) {
            return SafeArea(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handlebar indicator
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC4C7C7).withOpacity(0.5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Chăm sóc khách hàng",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B1C1C),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Chúng tôi luôn sẵn sàng hỗ trợ bạn 24/7. Vui lòng chọn kênh liên hệ thuận tiện nhất:",
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF444748),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildContactOption(
                      context,
                      icon: Icons.phone_in_talk_rounded,
                      title: "Hotline chăm sóc khách hàng",
                      subtitle: "1900 6868 (1.000đ/phút)",
                      color: const Color(0xFF2E7D32),
                      onTap: () {
                        // Xử lý gọi điện
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildContactOption(
                      context,
                      icon: Icons.chat_bubble_rounded,
                      title: "Chat trực tuyến qua Zalo / Messenger",
                      subtitle: "Phản hồi trong vòng 2 phút",
                      color: const Color(0xFF007AFF),
                      onTap: () {
                        // Xử lý mở chat
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildContactOption(
                      context,
                      icon: Icons.mail_rounded,
                      title: "Gửi Email phản hồi",
                      subtitle: "support@grandbuffet.vn",
                      color: const Color(0xFF735C00),
                      onTap: () {
                        // Xử lý gửi email
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildContactOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF9F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFC4C7C7).withOpacity(0.3),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B1C1C),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF747878),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Color(0xFF747878),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentMethodsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SafeArea(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handlebar indicator
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC4C7C7).withOpacity(0.5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Phương thức thanh toán",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B1C1C),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Quản lý thẻ tín dụng hoặc ví điện tử dùng để đặt bàn và thanh toán hóa đơn tiện lợi.",
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF444748),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Saved/linked methods header
                    const Text(
                      "PHƯƠNG THỨC ĐÃ LIÊN KẾT",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF735C00),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Visa
                    _buildPaymentMethodTile(
                      icon: Icons.credit_card_rounded,
                      title: "Visa •••• 8888",
                      subtitle: "Hết hạn 12/28 • Mặc định",
                      color: const Color(0xFF1A1F71), // Visa blue
                      isLinked: true,
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                    
                    // MoMo
                    _buildPaymentMethodTile(
                      icon: Icons.account_balance_wallet_rounded,
                      title: "Ví MoMo",
                      subtitle: "Liên kết: 098****888",
                      color: const Color(0xFFA50064), // MoMo pink
                      isLinked: true,
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                    
                    // ZaloPay (not linked example)
                    _buildPaymentMethodTile(
                      icon: Icons.wallet_giftcard_rounded,
                      title: "Ví ZaloPay",
                      subtitle: "Chưa liên kết tài khoản",
                      color: const Color(0xFF007AFF), // ZaloPay blue
                      isLinked: false,
                      onTap: () {},
                    ),
                    
                    const SizedBox(height: 28),
                    
                    // Actions
                    const Text(
                      "THÊM PHƯƠNG THỨC MỚI",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF735C00),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.add_card_rounded, size: 18),
                      label: const Text("Liên kết thẻ Visa / Mastercard / JCB"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.add_link_rounded, size: 18),
                      label: const Text("Liên kết ví MoMo hoặc ZaloPay"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        side: const BorderSide(color: Colors.black, width: 1),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPaymentMethodTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isLinked,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF9F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFC4C7C7).withOpacity(0.3),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B1C1C),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isLinked ? const Color(0xFF444748) : const Color(0xFF747878),
                      ),
                    ),
                  ],
                ),
              ),
              if (isLinked)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    "ĐÃ LIÊN KẾT",
                    style: TextStyle(
                      color: Color(0xFF2E7D32),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Color(0xFF747878),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
