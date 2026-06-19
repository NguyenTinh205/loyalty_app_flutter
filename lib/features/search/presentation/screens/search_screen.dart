import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _recentSearches = [
    'Thịt bò Wagyu',
    'Chi nhánh Quận 1',
    'Buffet Hải sản',
  ];

  void _clearAllSearches() {
    setState(() {
      _recentSearches.clear();
    });
  }

  void _removeSearchQuery(String query) {
    setState(() {
      _recentSearches.remove(query);
    });
  }

  void _onSearchSubmit(String query) {
    if (query.trim().isEmpty) return;
    setState(() {
      // Add to recent searches if not already present
      if (!_recentSearches.contains(query)) {
        _recentSearches.insert(0, query);
      }
    });
    // Implement or mock search action
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đang tìm kiếm: "$query"'),
        backgroundColor: const Color(0xFF735C00),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F8), // bg-background
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBF9F8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF000000), size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Tìm kiếm',
          style: TextStyle(
            color: Color(0xFF000000),
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input Section
            _buildSearchInput(),
            const SizedBox(height: 24),

            // Recent Searches Section
            if (_recentSearches.isNotEmpty) ...[
              _buildRecentSearchesHeader(),
              const SizedBox(height: 12),
              _buildRecentSearchesChips(),
              const SizedBox(height: 28),
            ],

            // Popular Categories Bento Grid
            _buildSectionTitle('Danh mục phổ biến'),
            const SizedBox(height: 16),
            _buildBentoGrid(),
            const SizedBox(height: 28),

            // Recommended Branches Section
            _buildSectionTitle('Chi nhánh đề xuất'),
            const SizedBox(height: 16),
            _buildRecommendedBranch(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchInput() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3F3), // bg-surface-container-low
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _searchController,
        onSubmitted: _onSearchSubmit,
        decoration: InputDecoration(
          hintText: 'Tìm kiếm món ăn, quầy bếp hoặc chi nhánh',
          hintStyle: const TextStyle(color: Color(0xFF747878), fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF747878)),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Color(0xFF747878)),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        ),
        onChanged: (text) {
          // Trigger state update to show/hide clear icon
          setState(() {});
        },
      ),
    );
  }

  Widget _buildRecentSearchesHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Tìm kiếm gần đây',
          style: TextStyle(
            color: Color(0xFF1B1C1C),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        TextButton(
          onPressed: _clearAllSearches,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Xóa tất cả',
            style: TextStyle(
              color: Color(0xFF735C00),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentSearchesChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _recentSearches.map((query) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEFEDED), // bg-surface-container
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.history, size: 16, color: Color(0xFF747878)),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  _searchController.text = query;
                  _onSearchSubmit(query);
                },
                child: Text(
                  query,
                  style: const TextStyle(
                    color: Color(0xFF1B1C1C),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _removeSearchQuery(query),
                child: const Icon(Icons.close, size: 14, color: Color(0xFF747878)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF1B1C1C),
        fontWeight: FontWeight.bold,
        fontSize: 18,
      ),
    );
  }

  Widget _buildBentoGrid() {
    return Column(
      children: [
        // Large Featured Category (Seafood Excellence)
        GestureDetector(
          onTap: () => _onSearchSubmit('Hải sản'),
          child: Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFC4C7C7).withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuBHv5BgNj8Dz6eek3GL1HMYXGfSJ6YkPtQQCQZKKbH3OwMsyfLwp1fTRdedWzewyoyiTEwfxJsHxMp3FDszUjcj22ogFBdniV1MB-bqp8TRE1cEAZurYBgBZLyZvU1dOL5ZVGghKL4w7w9PziAofn3SHXR68AZH66g_lX5SNJeeO2wXDHD1B8Bl_9FrnnWsG0lGu14-VbVvPjmYFCDvH-Su3FkVvmlaJpsr0eq9CYUG1Xlg3TNAffi1RlRx9sRCIT0og3KLBYFdg29E',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.8),
                            Colors.black.withOpacity(0.2),
                            Colors.transparent,
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF735C00), // secondary
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'NỔI BẬT',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Hải sản tươi sống',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Tôm hùm, Hàu, Cua hoàng đế...',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Sub Grid of Categories
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildSubCategoryCard(
              'Bò Wagyu thượng hạng',
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAnnWPmXtXyrOoaDCDn_36psX7uxIkp2Dj6VQ-56jKYTm4AO49Ivm3bLzha09WBzK0B-PwYFlrrF_c-uHnb3WduO4uwHVN_MtfCf3za3HEXyK4Qt27SvGrbDoRRwUA9tSIT4nICzeUmfCP_Wo8im9gEk7UCdXavDHU1q9bitUvJgHQUfNLjEQeQmFB6Dnn9LhrHa9-4HW-CAvHpSQeCCemPdy7pFilsES9R29GcNt7yrzrF4W5ZQByhNdhScfp-WliDpaHTHJbyNa9G',
              'Wagyu',
            ),
            _buildSubCategoryCard(
              'Bánh Dim Sum',
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDQjdzc5DvcDRvpajXRTebd8G8NXTrlvNj7vRWcvzDHSXCq8UwLzCQgds6fblb1K34QVdGyJWypJ55sn1PRi2m_TO-l23OM2WE3XGV6c0Ffia1HMXvansjWOQGEuOWuRtwo_ZDemf5RfZhFcGN1efC6Bd_SMJRIeAlD6L-tbpt8UvvG1LDzX_qAUbN0Roj4Gt5Yod-WGQDXR90yfcIOcXPBcvhk5Wmvm3L8KNFPKQUQAT0gX7qtc3V4YccPPAaO7WtzPN4HOMz5eo0x',
              'Dim Sum',
            ),
            _buildSubCategoryCard(
              'Bánh ngọt Pháp',
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDFxbesAlUv5IAZ_U0T4a0oGxLDNMeC1or5Nm-KdqBu7hfcDwu7gAZ5cN6V9bCg6TUuWpoi7hmRv0HLY1Foh3CknZOcDl2xVla7n5zrit8lI5Sh7_cogRGThUKYgq7yYkLjvp2u2ZiAwKe1LWaFWreKU_dico6jFpbgnmLiXTQ76Vo2t9y4xgWqMFfZERfyR4LDOoLfLgvFmT0EaSKbOLN2xQ3P3jZzjeqa0hwuo4hcQablx8tOcOwHd_YfOUFsWF7oZQmh32jL26NV',
              'Bánh ngọt',
            ),
            _buildSubCategoryCard(
              'Quầy Sushi',
              'https://lh3.googleusercontent.com/aida-public/AB6AXuD9BpbAqhctfuUGhQu6v8drmEd0Pw5r-2JgGEBTdmJLdJhT21ucVD_S9q3Nk5gEoFMaYsNBt3EQ7ooLNmumsYHbFcaQN7CpE8zbLaSXs2Y1m0969LKGLdL5I-OqHuZb-Sb_01ayu2VFkzmD0AM0isMDKEj9KaJAyjNILT4h6rn8v5OYBCKX0cF87OHkTVxbzW97kd1OSfhkpmKP81wOXCrZ42kFE6efz7t8DkrJpgIaMWqchi1jTiKTv8j2crHrCvZwcMMc09e9ecPw',
              'Sushi',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubCategoryCard(String title, String imageUrl, String query) {
    return GestureDetector(
      onTap: () => _onSearchSubmit(query),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFC4C7C7).withOpacity(0.3)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.4),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecommendedBranch() {
    return GestureDetector(
      onTap: () => _onSearchSubmit('Chi nhánh Quận 1'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3F3), // bg-surface-container-low
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFC4C7C7).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuBQrchSXdLawWB9HcG42rrMB3uGNugSuuc2KKZKCza0gYGEUfLrtfSvrwM0qIMImw_qLUn1py87XieLfFJhp4lN-R4kbo7vbtPCcXy5q86Lbui-CqpuWIb8dlRQc5NoGmUn-TaH8Z6ZfctTGLn-rs45_-GSxnOglgQ3BL9RlZ0wT3F9bwHCPWzCufkZl0aOKseY5wPwQjhivQW7bnFPAWe5nvTs66UoxN4EUbaDp7VcUde7HamRF4RAtyx10Vx_jmtuTYaH7N5EO4ii',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Epicurean Reserve - Quận 1',
                    style: TextStyle(
                      color: Color(0xFF000000),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.navigation_outlined, size: 14, color: Color(0xFF735C00)),
                      const SizedBox(width: 4),
                      const Text(
                        'Cách đây 0.8 km',
                        style: TextStyle(
                          color: Color(0xFF444748),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.star, size: 14, color: Color(0xFF735C00)),
                      const SizedBox(width: 4),
                      const Text(
                        '4.9 (2.3k đánh giá)',
                        style: TextStyle(
                          color: Color(0xFF444748),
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
