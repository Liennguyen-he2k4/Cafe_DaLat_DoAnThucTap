import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/models/cafe_model.dart';

class CafeInfoSheet extends StatelessWidget {
  final CafeModel cafe;
  final VoidCallback onDirectionPressed;
  final VoidCallback onReviewPressed;
  final VoidCallback onSavePressed;
  final VoidCallback? onTap;

  const CafeInfoSheet({
    super.key,
    required this.cafe,
    required this.onDirectionPressed,
    required this.onReviewPressed,
    required this.onSavePressed,
    this.onTap,
  });

  static const Color _primary = Color(0xFF154212);
  static const Color _surface = Color(0xFFF9FAF2);
  static const Color _surfaceVariant = Color(0xFFE2E3DC);
  static const Color _textVariant = Color(0xFF42493E);

  String _formatPrice(int price) {
    return '${price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
    )} ₫';
  }

  @override
  Widget build(BuildContext context) {
    final firstMenu =
    cafe.featuredMenu.isNotEmpty ? cafe.featuredMenu.first : 'Cafe';
    final firstPrice = cafe.prices[firstMenu];

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
        height: 155,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _surface.withOpacity(0.96),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: _surfaceVariant.withOpacity(0.9),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.16),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: CachedNetworkImage(
                imageUrl: cafe.imageUrl,
                width: 104,
                height: 104,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  width: 104,
                  height: 104,
                  color: _surfaceVariant,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  width: 104,
                  height: 104,
                  color: _surfaceVariant,
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cafe.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF191C18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _surfaceVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 15,
                              color: _primary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              cafe.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF191C18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    cafe.tags.take(2).join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _textVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$firstMenu${firstPrice != null ? ' • ${_formatPrice(firstPrice)}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _textVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: _primary,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                cafe.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _textVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),

                      _SheetActionButton(
                        icon: Icons.directions,
                        backgroundColor: _primary,
                        iconColor: Colors.white,
                        onTap: onDirectionPressed,
                      ),

                      const SizedBox(width: 6),

                      _SheetActionButton(
                        icon: Icons.rate_review_outlined,
                        backgroundColor: _surfaceVariant,
                        iconColor: _primary,
                        onTap: onReviewPressed,
                      ),

                      const SizedBox(width: 6),

                      _SheetActionButton(
                        icon: cafe.isFavorite
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        backgroundColor:
                        cafe.isFavorite ? _primary : _surfaceVariant,
                        iconColor: cafe.isFavorite ? Colors.white : _primary,
                        onTap: onSavePressed,
                      ),
                    ],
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
}

class _SheetActionButton extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _SheetActionButton({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 20,
        ),
      ),
    );
  }
}