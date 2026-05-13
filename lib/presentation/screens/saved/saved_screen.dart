import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cubits/favorite/favorite_cubit.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  static const Color _primary = Color(0xFF154212);
  static const Color _surface = Color(0xFFF9FAF2);
  static const Color _surfaceVariant = Color(0xFFE2E3DC);
  static const Color _textVariant = Color(0xFF42493E);

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoriteCubit>().state.favoriteCafes;

    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _surface,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
        centerTitle: false,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          'Đã lưu',
          style: TextStyle(
            color: Color(0xFF191C18),
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: favorites.isEmpty
          ? const Center(
        child: Text(
          'Chưa có quán nào được lưu',
          style: TextStyle(
            fontSize: 16,
            color: _textVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        itemCount: favorites.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final cafe = favorites[index];

          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _surfaceVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    cafe.imageUrl,
                    width: 82,
                    height: 82,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 82,
                      height: 82,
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
                      Text(
                        cafe.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF191C18),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cafe.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: _textVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 16,
                            color: _primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            cafe.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.bookmark,
                    color: _primary,
                  ),
                  onPressed: () {
                    context
                        .read<FavoriteCubit>()
                        .toggleFavorite(cafe);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}