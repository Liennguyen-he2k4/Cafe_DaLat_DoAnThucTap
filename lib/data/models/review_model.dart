class ReviewModel {
  final String id;
  final String cafeId;
  final String userId;
  final String userEmail;
  final double rating;
  final String comment;
  final List<String> imageUrls;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.cafeId,
    required this.userId,
    required this.userEmail,
    required this.rating,
    required this.comment,
    required this.imageUrls,
    required this.createdAt,
  });

  /// Dùng để lưu vào Firestore (camelCase)
  Map<String, dynamic> toMap() {
    return {
      'cafeId': cafeId,
      'userId': userId,
      'userEmail': userEmail,
      'rating': rating,
      'comment': comment,
      'imageUrls': imageUrls,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Đọc từ Firestore — field dùng camelCase
  factory ReviewModel.fromMap(Map<String, dynamic> map, String id) {
    return ReviewModel(
      id: id,
      cafeId: (map['cafeId'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      userEmail: (map['userEmail'] ?? '').toString(),
      rating: (map['rating'] ?? 0).toDouble(),
      comment: (map['comment'] ?? '').toString(),
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
              DateTime.now(),
    );
  }
}