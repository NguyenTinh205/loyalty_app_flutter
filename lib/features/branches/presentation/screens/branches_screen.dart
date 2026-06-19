import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class BranchesScreen extends StatelessWidget {
  const BranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F8), // bg-background in HTML
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Vị trí',
          style: TextStyle(
            color: Color(0xFF1B1C1C), // text-primary
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFFE4E2E2), // border-outline-variant
            height: 1,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined, color: Color(0xFF1B1C1C)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              height: 56, // h-14
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8), // rounded-lg
                border: Border.all(
                  color: const Color(0xFFC4C7C7).withOpacity(0.5),
                ),
              ),
              child: const TextField(
                decoration: InputDecoration(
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
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildBranchCard(
                  context: context,
                  name: 'Grand Buffet - Quận 1',
                  address: '123 Lê Lợi, Phường Bến Thành, Quận 1, TP. HCM',
                  distance: '0.5 km',
                  isOpen: true,
                  imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuB4293MyXYdQPhKvK1AcEBedOOUMbcGvTXB35xkJmEU2pVEP2d5inII-efca2CJ4sGbYIqqBO2PiFfhBzX3yoRewlLa2kViWzBkINElhXHlPAOr50cN8HJHzYIv558s90LBql5Ks1it0E2v0vTa0QEe2TkdbH-t_zBT0feiEmEH4Y-6kJB1lJCduNPnhku6DpF0qP5azEpt7mkJS6SN_oGm0dffHYxcAW8axx8MqJMz4oIQt32ClJggNIg99eJos7U1UjxJ2N2_8bMR',
                  phone: '028 3823 4567',
                ),
                _buildBranchCard(
                  context: context,
                  name: 'Grand Buffet - Quận 7',
                  address: '456 Nguyễn Văn Linh, Quận 7, TP. HCM',
                  distance: '3.2 km',
                  isOpen: true,
                  imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuANGXG4gutdlmM2JL2gZaW846m-9in5HGiY7FCGpC6HHfiL2WbgD1QyTf6NNUnSVeEIi14GfZ8HBaqpWvGLDAIYKu0Yd2F8AiIBU8gWiDwKkF6WC6fvjAeTUeJM3Pt_BWQVxjvsL6TqxZMVKhqDlsbvOJZdvXZcTDi-zfwLlWasxWI9OoNAfScM96jd87TExQm39S6eii_ZIbP2OClfkQncH4gWlnQrJTTLiZoH24JYI-GnVBO52n-8KO3I3AXQtmIbO9Mnbe5F0-fc',
                  phone: '028 5412 3456',
                ),
                _buildBranchCard(
                  context: context,
                  name: 'Grand Buffet - Thủ Đức',
                  address: '789 Võ Văn Ngân, TP. Thủ Đức, TP. HCM',
                  distance: '8.1 km',
                  isOpen: false,
                  imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDD9tF2NIH-sPXidm8OhvkkUtYR177nH_h08DPgM2mPVSLBq_k1joHQz77kTsmoCcZOLGozo72upQLJUHJq9r32QiviexjvgDlQMz5i0NwiXC7SqQ5LHPSmJcDsAjQNLv9As15drasr0fGvn5dlFTi1vH3ydIWn0CCSlWYKXz-cuK7GOwZjf0Kbonf4VqlzKh-0gl3Gn2uHHMjMtVS8kW8jBm2R77ScJFqcsVqtLTPB1DXGlqOLoVoL-YXVcVTlc3Wshis59VYM0wVv',
                  phone: '028 3722 8899',
                ),
                const SizedBox(height: 16),
              ],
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
    required String distance,
    required bool isOpen,
    required String imageUrl,
    required String phone,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white, // bg-surface-container-lowest
        borderRadius: BorderRadius.circular(12), // rounded-xl
        border: Border.all(
          color: const Color(0xFFC4C7C7).withOpacity(0.3), // border-outline-variant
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
                  height: 192, // h-48 in HTML (192px)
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
                    borderRadius: BorderRadius.circular(9999), // rounded-full
                  ),
                  child: Text(
                    isOpen ? 'Đang mở cửa' : 'Đóng cửa',
                    style: TextStyle(
                      color: isOpen ? const Color(0xFF16A34A) : const Color(0xFFBA1A1A),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              // Distance Chip (Top-Right)
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(9999), // rounded-full
                  ),
                  child: Text(
                    distance,
                    style: const TextStyle(
                      color: Colors.white,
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
                    color: Color(0xFF1B1C1C), // text-on-surface
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  address,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF444748), // text-on-surface-variant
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
