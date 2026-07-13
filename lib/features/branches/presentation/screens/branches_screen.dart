import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/di/injection.dart';
import '../controller/branches_bloc.dart';
import '../controller/branches_event.dart';
import '../controller/branches_state.dart';

class BranchesScreen extends StatelessWidget {  
  const BranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BranchesBloc>(
      create: (context) => sl<BranchesBloc>()..add(FetchBranches()),
      child: const _BranchesContentScreen(),
    );
  }
}

class _BranchesContentScreen extends StatefulWidget {
  const _BranchesContentScreen();

  @override
  State<_BranchesContentScreen> createState() => _BranchesContentScreenState();
}

class _BranchesContentScreenState extends State<_BranchesContentScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Danh sách các hình ảnh cửa hàng đẹp mắt để thay đổi ngẫu nhiên
  final List<String> _branchImages = [
    'https://images.unsplash.com/photo-1554118811-1e0d58224f24?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1498804103079-a6351b050096?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?q=80&w=600&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?q=80&w=600&auto=format&fit=crop',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Hệ thống cửa hàng',
          style: TextStyle(
            color: Color(0xFF1B1C1C),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFFE4E2E2),
            height: 1,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFC4C7C7).withOpacity(0.5),
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.toLowerCase();
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Tìm cửa hàng...',
                  hintStyle: TextStyle(
                    color: Color(0xFF747878),
                    fontSize: 16,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Color(0xFF747878),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // Branch list
          Expanded(
            child: BlocBuilder<BranchesBloc, BranchesState>(
              builder: (context, state) {
                if (state is BranchesLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF735C00)),
                  );
                } else if (state is BranchesLoaded) {
                  // Lọc chi nhánh theo query
                  final filteredBranches = state.branches.where((branch) {
                    final nameMatch = branch.name.toLowerCase().contains(_searchQuery);
                    final addressMatch = branch.address.toLowerCase().contains(_searchQuery);
                    return nameMatch || addressMatch;
                  }).toList();

                  if (filteredBranches.isEmpty) {
                    return const Center(
                      child: Text(
                        'Không tìm thấy cửa hàng nào',
                        style: TextStyle(color: Color(0xFF747878), fontSize: 16),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredBranches.length,
                    itemBuilder: (context, index) {
                      final branch = filteredBranches[index];
                      // Chọn ảnh tuần hoàn từ danh sách mẫu
                      final imageUrl = _branchImages[index % _branchImages.length];

                      return _buildBranchCard(
                        context: context,
                        name: branch.name,
                        address: branch.address,
                        isOpen: branch.isActive,
                        imageUrl: imageUrl,
                        phone: branch.phone,
                      );
                    },
                  );
                } else if (state is BranchesError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          state.message,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            context.read<BranchesBloc>().add(FetchBranches());
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF735C00),
                          ),
                          child: const Text('Tải lại', style: TextStyle(color: Colors.white)),
                        )
                      ],
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchCard({
    required BuildContext context,
    required String name,
    required String address,
    required bool isOpen,
    required String imageUrl,
    required String phone,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header with Image and overlays
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  imageUrl,
                  height: 192,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 192,
                    color: const Color(0xFFF5F3F3),
                    child: const Icon(Icons.store, size: 48, color: Color(0xFF747878)),
                  ),
                ),
              ),
              // Open/Closed Status Chip (Top-Left)
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    isOpen ? 'Đang hoạt động' : 'Tạm đóng cửa',
                    style: TextStyle(
                      color: isOpen ? const Color(0xFF16A34A) : const Color(0xFFBA1A1A),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Card Body
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B1C1C),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  address,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF444748),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Action row
                Row(
                  children: [
                    // Directions
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          // Mở Google Maps chỉ đường
                          final encoded = Uri.encodeComponent(address);
                          final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encoded');
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.near_me_outlined,
                                size: 20,
                                color: Color(0xFF735C00),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Chỉ đường',
                                style: TextStyle(
                                  color: Color(0xFF735C00),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    // Divider
                    Container(
                      height: 20,
                      width: 1,
                      color: const Color(0xFFC4C7C7).withOpacity(0.5),
                    ),
                    
                    // Contact Call
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            builder: (_) => _ContactSheet(name: name, phone: phone),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.phone_outlined,
                                size: 20,
                                color: Color(0xFF735C00),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Liên hệ',
                                style: TextStyle(
                                  color: Color(0xFF735C00),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Bottom sheet: Liên hệ chi nhánh
// ─────────────────────────────────────────────
class _ContactSheet extends StatelessWidget {
  final String name;
  final String phone;

  const _ContactSheet({required this.name, required this.phone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFC4C7C7),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Icon + tên chi nhánh
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF735C00).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.store_mall_directory_rounded, color: Color(0xFF735C00), size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B1C1C)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            phone,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF735C00), letterSpacing: 1.5),
          ),
          const SizedBox(height: 20),

          // Nút Gọi ngay (mở tel: trên trình duyệt/thiết bị)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final uri = Uri.parse('tel:${phone.replaceAll(' ', '')}');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                }
              },
              icon: const Icon(Icons.phone_rounded, size: 18),
              label: const Text('Gọi ngay', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF735C00),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Nút Copy số điện thoại
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: phone));
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Đã sao chép số: $phone'),
                    backgroundColor: const Color(0xFF735C00),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('Sao chép số điện thoại', style: TextStyle(fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF735C00),
                side: const BorderSide(color: Color(0xFF735C00)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
