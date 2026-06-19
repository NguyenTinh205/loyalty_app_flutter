import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../controller/home_bloc.dart';
import '../../../../features/loyalty/domain/entities/member.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<HomeBloc>()..add(FetchHomeData()),
      child: Scaffold(
        backgroundColor: const Color(0xFFFBF9F8),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFBF9F8),
          elevation: 0,
          centerTitle: false,
          titleSpacing: 16,
          title: BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              final name = (state is HomeLoaded) ? (state.member.fullName ?? 'Bạn') : 'Bạn';
              final avatarSeed = (state is HomeLoaded) ? state.member.phoneNumber : 'guest';
              final avatarUrl = 'https://api.dicebear.com/7.x/fun-emoji/png?seed=$avatarSeed';
              return Row(
                children: [
                  GestureDetector(
                    onTap: () => context.push('/profile'),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFFE4E2E2),
                      backgroundImage: NetworkImage(avatarUrl),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Xin chào,',
                        style: TextStyle(color: Color(0xFF747878), fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        name,
                        style: const TextStyle(color: Color(0xFF000000), fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Color(0xFF000000)),
              onPressed: () => context.push('/notifications'),
            ),
            IconButton(
              icon: const Icon(Icons.search, color: Color(0xFF000000)),
              onPressed: () => context.push('/search'),
            ),
          ],
        ),
        body: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF735C00)));
            } else if (state is HomeLoaded) {
              final member = state.member;
              return RefreshIndicator(
                color: const Color(0xFF735C00),
                onRefresh: () async {
                  context.read<HomeBloc>().add(FetchHomeData());
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LoyaltyCard(member: member),
                      const SizedBox(height: 24),
                      const _QuickActions(),
                      const SizedBox(height: 24),
                      const _FeaturedSection(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            } else if (state is HomeError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cloud_off_rounded,
                          color: Color(0xFFC62828),
                          size: 64,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Kết nối thất bại',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B1C1C),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF747878),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<HomeBloc>().add(FetchHomeData());
                        },
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                        label: const Text(
                          'THỬ LẠI',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF735C00),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

}

Color _parseHexColor(String? hexString, Color defaultColor) {
  if (hexString == null || hexString.isEmpty) return defaultColor;
  final buffer = StringBuffer();
  if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
  buffer.write(hexString.replaceFirst('#', ''));
  return Color(int.tryParse(buffer.toString(), radix: 16) ?? defaultColor.value);
}

class _LoyaltyCard extends StatelessWidget {
  final Member member;

  const _LoyaltyCard({required this.member});

  @override
  Widget build(BuildContext context) {
    final currentPoints = member.progress?.current ?? member.currentPoints;
    final nextTierPoints = member.progress?.target ?? member.tier?.minPoints ?? 1000;
    final progressVal = member.progress != null
        ? (member.progress!.percentage / 100.0)
        : (member.totalAccumulatedPoints / (nextTierPoints == 0 ? 1 : nextTierPoints));

    final tierColor = _parseHexColor(member.tier?.colorCode, const Color(0xFFFED65B));

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF303031),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  member.tier?.tierName.toUpperCase() ?? "MEMBER",
                  style: TextStyle(
                    color: tierColor, 
                    fontSize: 13, 
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                Icon(Icons.stars, color: tierColor),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "$currentPoints / $nextTierPoints điểm",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                Text(
                  member.progress != null ? "Lên hạng ${member.progress!.nextTierName}" : "Sắp nhận quà!",
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progressVal > 1.0 ? 1.0 : (progressVal < 0.0 ? 0.0 : progressVal),
                backgroundColor: Colors.white.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(tierColor),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: tierColor, size: 16),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      "Lưu ý: Việc đổi quà sẽ không ảnh hưởng đến tiến trình thăng hạng thành viên.", 
                      style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFFC4C7C7).withOpacity(0.3),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Status/Helper indicator pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFED65B).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.qr_code_scanner_rounded, size: 14, color: Color(0xFF735C00)),
                        SizedBox(width: 6),
                        Text(
                          "Đưa mã này cho nhân viên để tích điểm",
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF735C00),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Modern rounded barcode container
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBF9F8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFC4C7C7).withOpacity(0.2),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: RepaintBoundary(
                        child: BarcodeWidget(
                          barcode: Barcode.code128(),
                          data: member.barcode ?? '000000000',
                          width: double.infinity,
                          height: 40,
                          drawText: false,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Code pill badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF303031),
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF303031).withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      member.barcode ?? "SNK-0000-0000",
                      style: const TextStyle(
                        letterSpacing: 3,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFC4C7C7).withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ActionItem(
            icon: Icons.qr_code_scanner_rounded,
            label: "Quét mã QR",
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đang mở máy ảnh quét mã QR tại quầy...'),
                  backgroundColor: Color(0xFF735C00),
                ),
              );
            },
          ),
          _ActionItem(
            icon: Icons.location_on_outlined,
            label: "Tìm nhà hàng",
            onTap: () => context.push('/branches'),
          ),
          _ActionItem(
            icon: Icons.confirmation_number_outlined,
            label: "Voucher",
            onTap: () => context.push('/rewards'),
          ),
          _ActionItem(
            icon: Icons.history_rounded,
            label: "Lịch sử GD",
            onTap: () => context.push('/history'),
          ),
        ],
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFFED65B).withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Center(
                child: Icon(
                  icon,
                  color: const Color(0xFF735C00),
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1B1C1C),
          ),
        ),
      ],
    );
  }
}

class _FeaturedSection extends StatefulWidget {
  const _FeaturedSection();

  @override
  State<_FeaturedSection> createState() => _FeaturedSectionState();
}

class _FeaturedSectionState extends State<_FeaturedSection> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Chương trình ưu đãi", 
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B1C1C),
              ),
            ),
            TextButton(
              onPressed: () {}, 
              child: const Text(
                "Tất cả", 
                style: TextStyle(
                  color: Color(0xFF735C00),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 250,
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: [
              
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: const DecorationImage(
                    image: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuBHv5BgNj8Dz6eek3GL1HMYXGfSJ6YkPtQQCQZKKbH3OwMsyfLwp1fTRdedWzewyoyiTEwfxJsHxMp3FDszUjcj22ogFBdniV1MB-bqp8TRE1cEAZurYBgBZLyZvU1dOL5ZVGghKL4w7w9PziAofn3SHXR68AZH66g_lX5SNJeeO2wXDHD1B8Bl_9FrnnWsG0lGu14-VbVvPjmYFCDvH-Su3FkVvmlaJpsr0eq9CYUG1Xlg3TNAffi1RlRx9sRCIT0og3KLBYFdg29E'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFED65B), 
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              "THƯỢNG HẠNG", 
                              style: TextStyle(
                                fontSize: 10, 
                                fontWeight: FontWeight.bold, 
                                color: Color(0xFF745C00),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Buffet Hải Sản Hoàng Gia", 
                            style: TextStyle(
                              color: Colors.white, 
                              fontSize: 22, 
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            "Tôm hùm, cua hoàng đế, hàu tơ và vang trắng không giới hạn.", 
                            style: TextStyle(
                              color: Colors.white70, 
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "699.000đ", 
                                style: TextStyle(
                                  color: Color(0xFFFED65B), 
                                  fontSize: 20, 
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => context.push('/booking'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  "Đặt bàn ngay", 
                                  style: TextStyle(color: Colors.white),
                                ),
                              )
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
              // Slide 2: Premium Wagyu Feast
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: const DecorationImage(
                    image: NetworkImage('https://images.unsplash.com/photo-1544025162-d76694265947?w=800&auto=format&fit=crop&q=60'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFED65B), 
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              "BÁN CHẠY", 
                              style: TextStyle(
                                fontSize: 10, 
                                fontWeight: FontWeight.bold, 
                                color: Color(0xFF745C00),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Premium Wagyu Feast", 
                            style: TextStyle(
                              color: Colors.white, 
                              fontSize: 22, 
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            "Thịt bò Wagyu vân mỡ tuyệt hảo cùng quầy lẩu nướng đa dạng chuẩn Nhật.", 
                            style: TextStyle(
                              color: Colors.white70, 
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "499.000đ", 
                                style: TextStyle(
                                  color: Color(0xFFFED65B), 
                                  fontSize: 20, 
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => context.push('/booking'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  "Đặt bàn ngay", 
                                  style: TextStyle(color: Colors.white),
                                ),
                              )
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
              // Slide 3: Dimsum Weekend
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: const DecorationImage(
                    image: NetworkImage('https://images.unsplash.com/photo-1563245372-f21724e3856d?w=800&auto=format&fit=crop&q=60'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFED65B), 
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              "MỚI LẠ", 
                              style: TextStyle(
                                fontSize: 10, 
                                fontWeight: FontWeight.bold, 
                                color: Color(0xFF745C00),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Dimsum & Tea Weekend", 
                            style: TextStyle(
                              color: Colors.white, 
                              fontSize: 22, 
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            "Thưởng thức xửng hấp nóng hổi cùng trà hoa thượng hạng mỗi thứ 7 & CN.", 
                            style: TextStyle(
                              color: Colors.white70, 
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "299.000đ", 
                                style: TextStyle(
                                  color: Color(0xFFFED65B), 
                                  fontSize: 20, 
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => context.push('/booking'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  "Đặt bàn ngay", 
                                  style: TextStyle(color: Colors.white),
                                ),
                              )
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: _currentPage == index ? 16 : 6,
              decoration: BoxDecoration(
                color: _currentPage == index ? const Color(0xFF735C00) : const Color(0xFFC4C7C7),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}
