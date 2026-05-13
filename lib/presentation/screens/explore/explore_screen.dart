import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../../../data/dummy/dummy_cafes.dart';
import '../../../data/models/cafe_model.dart';
import '../../../cubits/filter/filter_cubit.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/filter_bottom_sheet.dart';
import '../detail/cafe_detail_screen.dart';
import '../profile/profile_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = '';
  List<CafeModel> _filteredCafes = [];

  static const Color _primary = Color(0xFF154212);
  static const Color _surface = Color(0xFFF9FAF2);

  // Danh mục tương ứng với tags trong FilterBottomSheet
  static const List<_Category> _categories = [
    _Category(label: 'Tất cả', value: '', icon: Icons.grid_view_rounded),
    _Category(label: 'View đẹp', value: 'view đẹp', icon: Icons.landscape),
    _Category(label: 'Yên tĩnh', value: 'yên tĩnh', icon: Icons.self_improvement),
    _Category(label: 'Chill', value: 'chill', icon: Icons.weekend),
    _Category(label: 'Săn mây', value: 'săn mây', icon: Icons.cloud),
    _Category(label: 'Sống ảo', value: 'sống ảo', icon: Icons.camera_alt),
    _Category(label: 'Vintage', value: 'vintage', icon: Icons.auto_awesome),
    _Category(label: 'Hoàng hôn', value: 'hoàng hôn', icon: Icons.wb_twilight),
  ];

  // Gợi ý hôm nay – dùng ảnh từ dummy cafes
  List<_PromoData> get _promos {
    final cafes = dummyCafes;
    return [
      _PromoData(
        cafe: cafes.firstWhere((c) => c.id == '1'),
        badge: 'GIẢM 20%',
        badgeColor: _primary,
        title: 'Trải nghiệm sương sớm',
        subtitle: 'Tại không gian nguyên bản',
      ),
      _PromoData(
        cafe: cafes.firstWhere((c) => c.id == '9'),
        badge: 'MỚI RA MẮT',
        badgeColor: const Color(0xFF556158),
        title: 'Hoàng hôn Đà Lạt',
        subtitle: 'View hoàng hôn siêu đẹp',
      ),
      _PromoData(
        cafe: cafes.firstWhere((c) => c.id == '5'),
        badge: 'NỔI BẬT',
        badgeColor: const Color(0xFF8B6914),
        title: 'Săn mây buổi sớm',
        subtitle: 'View săn mây cực đỉnh',
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _filteredCafes = List.from(dummyCafes);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    setState(() {
      _filteredCafes = dummyCafes.where((cafe) {
        final query = _searchController.text.toLowerCase().trim();
        final matchSearch = query.isEmpty ||
            cafe.name.toLowerCase().contains(query) ||
            cafe.address.toLowerCase().contains(query) ||
            cafe.tags.any((t) => t.toLowerCase().contains(query));

        final matchTag = _selectedCategory.isEmpty ||
            cafe.tags.contains(_selectedCategory);

        return matchSearch && matchTag;
      }).toList();
    });
  }

  void _onCategoryTap(String value) {
    setState(() => _selectedCategory = value);
    _applyFilters();
  }

  void _onSearchChanged(String query) => _applyFilters();

  Future<void> _openFilter() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FilterBottomSheet(),
    );
    if (!mounted) return;
    final filterState = context.read<FilterCubit>().state;
    if (filterState.selectedTag.isNotEmpty) {
      setState(() => _selectedCategory = filterState.selectedTag);
    }
    _applyFilters();
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Icon(Icons.notifications_none, size: 56, color: _primary),
            const SizedBox(height: 16),
            const Text(
              'Thông báo',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Bạn chưa có thông báo mới.',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Khám phá',
                      style: TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800,
                        color: Color(0xFF191C18),
                      ),
                    ),
                    Row(
                      children: [
                        // Chuông thông báo
                        _CircleButton(
                          icon: Icons.notifications_outlined,
                          onTap: _showNotifications,
                        ),
                        const SizedBox(width: 12),
                        // Avatar → Profile
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ProfileScreen()),
                          ),
                          child: Container(
                            width: 42, height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFC2C9BB), width: 2),
                              color: const Color(0xFFE7E9E1),
                            ),
                            child: ClipOval(
                              child: auth.photoUrl.isNotEmpty
                                  ? Image.network(auth.photoUrl, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.person, color: _primary, size: 22))
                                  : const Icon(Icons.person, color: _primary, size: 22),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Search bar ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEFE7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFC2C9BB).withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 16, right: 8),
                        child: Icon(Icons.search, color: _primary),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          decoration: const InputDecoration(
                            hintText: 'Tìm quán cà phê, không gian...',
                            hintStyle: TextStyle(color: Color(0xFF42493E), fontSize: 15),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          style: const TextStyle(color: Color(0xFF191C18), fontSize: 15),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(Icons.clear, color: Color(0xFF556158), size: 20),
                          ),
                        ),
                      // Nhấn icon filter → mở FilterBottomSheet
                      GestureDetector(
                        onTap: _openFilter,
                        child: const Padding(
                          padding: EdgeInsets.only(right: 14, left: 8),
                          child: Icon(Icons.tune, color: Color(0xFF556158)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Danh mục (clickable) ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text('Danh mục',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
                              color: Color(0xFF191C18))),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final cat = _categories[i];
                          final isActive = _selectedCategory == cat.value;
                          return GestureDetector(
                            onTap: () => _onCategoryTap(cat.value),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isActive ? _primary : const Color(0xFFE7E9E1),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: isActive ? _primary : const Color(0xFFD2D5CC),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(cat.icon, size: 16,
                                      color: isActive ? const Color(0xFF9DD090) : const Color(0xFF191C18)),
                                  const SizedBox(width: 6),
                                  Text(cat.label,
                                      style: TextStyle(
                                        fontSize: 14, fontWeight: FontWeight.w600,
                                        color: isActive ? Colors.white : const Color(0xFF191C18),
                                      )),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Gợi ý hôm nay ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text('Gợi ý hôm nay',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
                              color: Color(0xFF191C18))),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 170,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _promos.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (_, i) {
                          final p = _promos[i];
                          return GestureDetector(
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => CafeDetailScreen(cafe: p.cafe))),
                            child: _PromoCard(
                              imageUrl: p.cafe.imageUrl,
                              badge: p.badge,
                              badgeColor: p.badgeColor,
                              title: p.title,
                              subtitle: p.subtitle,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Gần bạn ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Gần bạn',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
                            color: Color(0xFF191C18))),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategory = '';
                          _searchController.clear();
                          _filteredCafes = List.from(dummyCafes);
                        });
                      },
                      child: const Text('Xem tất cả',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                              color: _primary)),
                    ),
                  ],
                ),
              ),
            ),

            if (_filteredCafes.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.search_off, size: 48, color: Color(0xFFC2C9BB)),
                        SizedBox(height: 12),
                        Text('Không tìm thấy quán nào.',
                            style: TextStyle(color: Color(0xFF556158), fontSize: 16)),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final cafe = _filteredCafes[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: GestureDetector(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => CafeDetailScreen(cafe: cafe))),
                          child: _CafeCard(cafe: cafe),
                        ),
                      );
                    },
                    childCount: _filteredCafes.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Helper models ──

class _Category {
  final String label;
  final String value;
  final IconData icon;
  const _Category({required this.label, required this.value, required this.icon});
}

class _PromoData {
  final CafeModel cafe;
  final String badge;
  final Color badgeColor;
  final String title;
  final String subtitle;
  const _PromoData({
    required this.cafe, required this.badge, required this.badgeColor,
    required this.title, required this.subtitle,
  });
}

// ── Widgets ──

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFE7E9E1),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(width: 42, height: 42,
            child: Icon(icon, size: 22, color: const Color(0xFF191C18))),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  final String imageUrl;
  final String badge;
  final Color badgeColor;
  final String title;
  final String subtitle;

  const _PromoCard({
    required this.imageUrl, required this.badge, required this.badgeColor,
    required this.title, required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0xFFEDEFE7),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(imageUrl, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFD9E6DA),
                  child: const Center(child: Icon(Icons.local_cafe, size: 48,
                      color: Color(0xFF154212))))),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter, end: Alignment.topCenter,
                colors: [Color(0xCC191C18), Colors.transparent],
              ),
            ),
          ),
          Positioned(
            left: 16, bottom: 16, right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor, borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(badge,
                      style: const TextStyle(color: Colors.white, fontSize: 10,
                          fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                ),
                const SizedBox(height: 6),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 18,
                        fontWeight: FontWeight.w700)),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFFE2E3DC), fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CafeCard extends StatelessWidget {
  final CafeModel cafe;
  const _CafeCard({required this.cafe});

  static const Color _primary = Color(0xFF154212);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFC2C9BB).withOpacity(0.4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16,
              offset: const Offset(0, 4)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 180,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(cafe.imageUrl, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFE7E9E1),
                        child: const Icon(Icons.local_cafe, size: 48, color: _primary))),
                Positioned(
                  top: 12, right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAF2).withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite_border, size: 20,
                        color: Color(0xFF191C18)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(cafe.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
                              color: Color(0xFF191C18))),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9E6DA),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, size: 14, color: _primary),
                          const SizedBox(width: 3),
                          Text(cafe.rating.toString(),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                                  color: _primary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 15,
                        color: Color(0xFF42493E)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(cafe.address, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF42493E))),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8, runSpacing: 6,
                  children: cafe.tags.map((tag) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7E9E1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(tag,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                            color: _primary)),
                  )).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
