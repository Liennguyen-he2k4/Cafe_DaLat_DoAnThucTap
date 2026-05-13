import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/cafe_model.dart';
import '../../../data/services/image_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/review_provider.dart';

class WriteReviewScreen extends StatefulWidget {
  final CafeModel cafe;

  const WriteReviewScreen({
    super.key,
    required this.cafe,
  });

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  final _commentCtrl = TextEditingController();
  final _imageService = ImageService();

  /// Mỗi phần tử: (tên file, bytes) — dùng được cả Web lẫn Mobile
  final List<(String name, List<int> bytes)> _images = [];
  int _rating = 0;

  static const Color _primary = Color(0xFF154212);
  static const Color _surface = Color(0xFFF9FAF2);
  static const Color _secondaryContainer = Color(0xFFD9E6DA);
  static const Color _onSecondaryContainer = Color(0xFF5B675E);
  static const Color _outlineVariant = Color(0xFFC2C9BB);
  static const Color _outline = Color(0xFF72796E);

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final reviewProvider = context.watch<ReviewProvider>();

    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 2,
        titleSpacing: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Đánh giá ${widget.cafe.name}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Chấm sao ──────────────────────────────────────────────
            const Text(
              'Chấm sao',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF191C18),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (index) {
                final filled = index < _rating;
                return GestureDetector(
                  onTap: () => setState(() => _rating = index + 1),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      filled ? Icons.star : Icons.star_border,
                      size: 42,
                      color: _primary,
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 24),

            // ── Nhập nhận xét ──────────────────────────────────────────
            TextField(
              controller: _commentCtrl,
              maxLines: 5,
              style: const TextStyle(fontSize: 16, color: Color(0xFF191C18)),
              decoration: InputDecoration(
                hintText: 'Nhập nhận xét...',
                hintStyle: TextStyle(
                  fontSize: 16,
                  color: _outline.withOpacity(0.8),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _primary, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Ảnh đã chọn ──────────────────────────────────────────
            if (_images.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _images.map((img) {
                  final bytes = Uint8List.fromList(img.$2);
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          bytes,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => setState(() => _images.remove(img)),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            // ── Chụp ảnh / Chọn ảnh ──────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _photoButton(
                    icon: Icons.camera_alt_outlined,
                    label: 'Chụp ảnh',
                    onPressed: () async {
                      final result = await _imageService.takePhoto();
                      if (result != null) setState(() => _images.add(result));
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _photoButton(
                    icon: Icons.image_outlined,
                    label: 'Chọn ảnh',
                    onPressed: () async {
                      final result = await _imageService.pickFromGallery();
                      if (result != null) setState(() => _images.add(result));
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // ── Gửi đánh giá ─────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: const StadiumBorder(),
                ),
                onPressed: reviewProvider.isSubmitting
                    ? null
                    : () async {
                        final user = auth.user;
                        if (user == null) return;

                        final ok = await reviewProvider.submitReview(
                          cafeId: widget.cafe.id,
                          userId: user.uid,
                          userEmail: user.email ?? '',
                          rating: _rating > 0 ? _rating.toDouble() : 5.0,
                          comment: _commentCtrl.text.trim(),
                          images: _images,
                        );

                        if (!context.mounted) return;

                        if (ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Gửi đánh giá thành công!'),
                            ),
                          );
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                reviewProvider.error ?? 'Gửi đánh giá thất bại',
                              ),
                            ),
                          );
                        }
                      },
                child: reviewProvider.isSubmitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Gửi đánh giá',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _photoButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: _onSecondaryContainer),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _onSecondaryContainer,
          letterSpacing: 0.5,
        ),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: _secondaryContainer,
        side: BorderSide(color: _outlineVariant),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
      ),
    );
  }
}