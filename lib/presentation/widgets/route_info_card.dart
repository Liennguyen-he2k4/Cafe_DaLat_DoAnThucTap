import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/map/map_cubit.dart';
import '../../data/services/directions_service.dart';

class RouteInfoCard extends StatelessWidget {
  final String distance;
  final String duration;

  const RouteInfoCard({
    super.key,
    required this.distance,
    required this.duration,
  });

  static const Color _primary = Color(0xFF154212);
  static const Color _surface = Color(0xFFF9FAF2);

  @override
  Widget build(BuildContext context) {
    final mapState = context.watch<MapCubit>().state;
    final mode = mapState.transportMode;
    final isLoading = mapState.isLoadingRoute;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mode Toggle
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E3DC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _ModeTab(
                  icon: Icons.directions_walk,
                  label: 'Đi bộ',
                  isActive: mode == TransportMode.walking,
                  onTap: () => context.read<MapCubit>().setTransportMode(TransportMode.walking),
                ),
                _ModeTab(
                  icon: Icons.directions_car,
                  label: 'Xe hơi',
                  isActive: mode == TransportMode.driving,
                  onTap: () => context.read<MapCubit>().setTransportMode(TransportMode.driving),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (isLoading)
            const SizedBox(
              height: 32,
              width: 32,
              child: CircularProgressIndicator(strokeWidth: 3, color: _primary),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _InfoItem(
                  icon: mode == TransportMode.walking
                      ? Icons.directions_walk
                      : Icons.directions_car,
                  label: distance,
                  subLabel: mode == TransportMode.walking ? '≈ 5 km/h' : '≈ 30-40 km/h',
                ),
                Container(width: 1, height: 48, color: const Color(0xFFD2D5CC)),
                _InfoItem(
                  icon: Icons.schedule,
                  label: duration,
                  subLabel: 'Thời gian ước tính',
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ModeTab({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  static const Color _primary = Color(0xFF154212);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? _primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: isActive ? Colors.white : _primary),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isActive ? Colors.white : _primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subLabel;

  const _InfoItem({
    required this.icon,
    required this.label,
    this.subLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: const Color(0xFF154212)),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Color(0xFF191C18),
              ),
            ),
          ],
        ),
        if (subLabel != null)
          Text(
            subLabel!,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
      ],
    );
  }
}