class CafeModel {
  final String id;
  final String name;
  final String imageUrl;
  final String address;
  final String phone;
  final String description;
  final String openingHours;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final List<String> featuredMenu;
  final Map<String, int> prices;
  final List<String> tags;
  final bool isOpen;
  final bool isFavorite;

  CafeModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.address,
    required this.phone,
    required this.description,
    required this.openingHours,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewCount,
    required this.featuredMenu,
    required this.prices,
    required this.tags,
    required this.isOpen,
    required this.isFavorite,
  });

  /// Tạo CafeModel từ Firestore document data
  factory CafeModel.fromMap(Map<String, dynamic> map, String id) {
    return CafeModel(
      id: id,
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
      description: map['description'] ?? '',
      openingHours: map['openingHours'] ?? '',
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      rating: (map['rating'] ?? 0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      featuredMenu: List<String>.from(map['featuredMenu'] ?? []),
      prices: Map<String, int>.from(map['prices'] ?? {}),
      tags: List<String>.from(map['tags'] ?? []),
      isOpen: map['isOpen'] ?? false,
      // isFavorite không lưu trong DB, luôn = false khi load
      isFavorite: false,
    );
  }

  /// Chuyển thành Map để lưu vào Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'imageUrl': imageUrl,
      'address': address,
      'phone': phone,
      'description': description,
      'openingHours': openingHours,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'reviewCount': reviewCount,
      'featuredMenu': featuredMenu,
      'prices': prices,
      'tags': tags,
      'isOpen': isOpen,
    };
  }

  CafeModel copyWith({
    String? id,
    String? name,
    String? imageUrl,
    String? address,
    String? phone,
    String? description,
    String? openingHours,
    double? latitude,
    double? longitude,
    double? rating,
    int? reviewCount,
    List<String>? featuredMenu,
    Map<String, int>? prices,
    List<String>? tags,
    bool? isOpen,
    bool? isFavorite,
  }) {
    return CafeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      description: description ?? this.description,
      openingHours: openingHours ?? this.openingHours,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      featuredMenu: featuredMenu ?? this.featuredMenu,
      prices: prices ?? this.prices,
      tags: tags ?? this.tags,
      isOpen: isOpen ?? this.isOpen,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}