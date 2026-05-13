import 'package:flutter/material.dart';

class CafeMarkerWidget extends StatelessWidget {
  final bool isSelected;

  const CafeMarkerWidget({
    super.key,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final double size = isSelected ? 52 : 42;

    return AnimatedScale(
      duration: const Duration(milliseconds: 180),
      scale: isSelected ? 1.12 : 1,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.location_on,
              size: size,
              color: isSelected ? Colors.red.shade700 : Colors.redAccent,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            Positioned(
              top: size * 0.22,
              child: Container(
                width: size * 0.22,
                height: size * 0.22,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}