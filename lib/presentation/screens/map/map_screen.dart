import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../detail/cafe_detail_screen.dart';
import '../review/write_review_screen.dart';
import '../../../data/models/cafe_model.dart';
import '../../../cubits/cafe/cafe_cubit.dart';
import '../../../cubits/cafe/cafe_state.dart';
import '../../../cubits/favorite/favorite_cubit.dart';
import '../../../cubits/filter/filter_cubit.dart';
import '../../../cubits/filter/filter_state.dart';
import '../../../cubits/map/map_cubit.dart';
import '../../../cubits/map/map_state.dart';
import '../../widgets/cafe_info_sheet.dart';
import '../../widgets/filter_bottom_sheet.dart';
import '../../widgets/route_info_card.dart';
import '../../widgets/search_bar_widget.dart';
import '../profile/profile_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  static const Color _primary = Color(0xFF154212);
  static const Color _surface = Color(0xFFF9FAF2);

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      await context.read<CafeCubit>().loadCafes();
      await context.read<MapCubit>().loadCurrentLocation();
    });
  }

  void _onCafeTap(CafeModel cafe) {
    context.read<MapCubit>().setSelectedCafe(cafe);

    _mapController.move(
      LatLng(cafe.latitude, cafe.longitude),
      16,
    );
  }

  void _resetMapSelection() {
    context.read<MapCubit>().clearRoute();
  }

  Future<void> _openFilter() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FilterBottomSheet(),
    );

    if (!mounted) return;

    final filterState = context.read<FilterCubit>().state;

    context.read<CafeCubit>().applyFilters(
      minRating: filterState.minRating,
      isOpen: filterState.isOpen,
      tag: filterState.selectedTag,
    );
  }

  void _moveToCurrentLocation() {
    final pos = context.read<MapCubit>().state.currentPosition;

    if (pos != null) {
      _mapController.move(pos, 14.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapState = context.watch<MapCubit>().state;
    final cafeState = context.watch<CafeCubit>().state;
    final favoriteCubit = context.watch<FavoriteCubit>();

    final currentPosition =
        mapState.currentPosition ?? const LatLng(11.9404, 108.4583);

    final selectedCafe = mapState.selectedCafe;
    final selectedCafeWithFavorite = selectedCafe == null
        ? null
        : selectedCafe.copyWith(
      isFavorite: favoriteCubit.isFavorite(selectedCafe.id),
    );

    return Scaffold(
      backgroundColor: _surface,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: currentPosition,
              initialZoom: 13.5,
              minZoom: 3,
              maxZoom: 18,
              onTap: (_, __) => _resetMapSelection(),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.my_app',
                maxZoom: 18,
                minZoom: 3,
                retinaMode: RetinaMode.isHighDensity(context),
                tileProvider: NetworkTileProvider(),
              ),
              if (mapState.routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: mapState.routePoints,
                      strokeWidth: 5,
                      color: _primary,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: currentPosition,
                    width: 46,
                    height: 46,
                    child: const _CurrentLocationMarker(),
                  ),
                  ...cafeState.filteredCafes.map((cafe) {
                    final isSelected = mapState.selectedCafe?.id == cafe.id;

                    return Marker(
                      point: LatLng(
                        cafe.latitude,
                        cafe.longitude,
                      ),
                      width: isSelected ? 58 : 46,
                      height: isSelected ? 58 : 46,
                      child: GestureDetector(
                        onTap: () => _onCafeTap(cafe),
                        child: _CafeMarkerPin(
                          isSelected: isSelected,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SearchBarWidget(
                          onChanged: context.read<CafeCubit>().search,
                          onFilterPressed: _openFilter,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _AvatarButton(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _QuickFilters(
                    onSelected: (tag) {
                      final fs = context.read<FilterCubit>().state;

                      context.read<CafeCubit>().applyFilters(
                        minRating: fs.minRating,
                        isOpen: fs.isOpen,
                        tag: tag == 'Tất cả' ? null : tag,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          if (mapState.distanceText.isNotEmpty)
            Positioned(
              top: 150,
              left: 20,
              right: 20,
              child: RouteInfoCard(
                distance: mapState.distanceText,
                duration: mapState.durationText,
              ),
            ),

          Positioned(
            right: 20,
            bottom: mapState.selectedCafe != null ? 235 : 120,
            child: Column(
              children: [
                _ZoomControl(
                  icon: Icons.add,
                  topRounded: true,
                  onTap: () {
                    final newZoom =
                    (_mapController.camera.zoom + 1).clamp(3.0, 18.0);

                    _mapController.move(
                      _mapController.camera.center,
                      newZoom,
                    );
                  },
                ),
                Container(
                  width: 52,
                  height: 1,
                  color: Colors.black.withOpacity(0.08),
                ),
                _ZoomControl(
                  icon: Icons.remove,
                  bottomRounded: true,
                  onTap: () {
                    final newZoom =
                    (_mapController.camera.zoom - 1).clamp(3.0, 18.0);

                    _mapController.move(
                      _mapController.camera.center,
                      newZoom,
                    );
                  },
                ),
                const SizedBox(height: 12),
                _CircleMapButton(
                  icon: Icons.my_location,
                  onTap: _moveToCurrentLocation,
                ),
              ],
            ),
          ),

          if (selectedCafeWithFavorite != null)
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: CafeInfoSheet(
                cafe: selectedCafeWithFavorite,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CafeDetailScreen(
                        cafe: selectedCafeWithFavorite,
                      ),
                    ),
                  );
                },
                onDirectionPressed: () async {
                  await context.read<MapCubit>().drawRouteToCafe(selectedCafeWithFavorite);
                },
                onReviewPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WriteReviewScreen(
                        cafe: selectedCafeWithFavorite,
                      ),
                    ),
                  );
                },
                onSavePressed: () {
                  final wasFavorite =
                  favoriteCubit.isFavorite(selectedCafeWithFavorite.id);

                  context
                      .read<FavoriteCubit>()
                      .toggleFavorite(selectedCafeWithFavorite);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        wasFavorite ? 'Đã bỏ lưu quán' : 'Đã lưu quán',
                      ),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ),
          if (cafeState.isLoading)
            const Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: CircularProgressIndicator(
                    color: _primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CafeMarkerPin extends StatelessWidget {
  final bool isSelected;

  const _CafeMarkerPin({
    required this.isSelected,
  });

  static const Color _primary = Color(0xFF154212);

  @override
  Widget build(BuildContext context) {
    final double size = isSelected ? 54 : 42;

    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isSelected ? _primary : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.22),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(
          Icons.local_cafe,
          color: isSelected ? Colors.white : _primary,
          size: isSelected ? 30 : 24,
        ),
      ),
    );
  }
}

class _CurrentLocationMarker extends StatelessWidget {
  const _CurrentLocationMarker();

  static const Color _primary = Color(0xFF154212);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _primary.withOpacity(0.18),
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: _primary,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 3,
          ),
        ),
      ),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AvatarButton({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF9FAF2),
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white,
              width: 2,
            ),
          ),
          child: const Icon(
            Icons.person,
            color: Color(0xFF154212),
          ),
        ),
      ),
    );
  }
}

class _QuickFilters extends StatelessWidget {
  final ValueChanged<String> onSelected;

  const _QuickFilters({
    required this.onSelected,
  });

  // Một vài tag nổi bật lấy từ FilterBottomSheet.availableTags
  static const List<_QuickTag> _tags = [
    _QuickTag(label: 'Tất cả', value: ''),
    _QuickTag(label: 'View đẹp', value: 'view đẹp', icon: Icons.landscape),
    _QuickTag(label: 'Yên tĩnh', value: 'yên tĩnh', icon: Icons.self_improvement),
    _QuickTag(label: 'Chill', value: 'chill', icon: Icons.weekend),
    _QuickTag(label: 'Săn mây', value: 'săn mây', icon: Icons.cloud),
    _QuickTag(label: 'Sống ảo', value: 'sống ảo', icon: Icons.camera_alt),
  ];

  @override
  Widget build(BuildContext context) {
    final currentTag = context.watch<FilterCubit>().state.selectedTag;

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _tags.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final tag = _tags[index];
          final isSelected = currentTag == tag.value;

          return GestureDetector(
            onTap: () {
              context.read<FilterCubit>().setTag(tag.value);
              onSelected(tag.value.isEmpty ? 'Tất cả' : tag.value);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF154212)
                    : Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF154212)
                      : const Color(0xFFE2E3DC),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (tag.icon != null) ...[
                    Icon(
                      tag.icon,
                      size: 16,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF154212),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    tag.label,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF191C18),
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuickTag {
  final String label;
  final String value;
  final IconData? icon;

  const _QuickTag({
    required this.label,
    required this.value,
    this.icon,
  });
}

class _ZoomControl extends StatelessWidget {
  final IconData icon;
  final bool topRounded;
  final bool bottomRounded;
  final VoidCallback onTap;

  const _ZoomControl({
    required this.icon,
    required this.onTap,
    this.topRounded = false,
    this.bottomRounded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.92),
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(topRounded ? 18 : 0),
        bottom: Radius.circular(bottomRounded ? 18 : 0),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(topRounded ? 18 : 0),
          bottom: Radius.circular(bottomRounded ? 18 : 0),
        ),
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(
            icon,
            color: Colors.black,
            size: 28,
          ),
        ),
      ),
    );
  }
}

class _CircleMapButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleMapButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.92),
      shape: const CircleBorder(),
      elevation: 6,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(
            icon,
            color: const Color(0xFF154212),
          ),
        ),
      ),
    );
  }
}