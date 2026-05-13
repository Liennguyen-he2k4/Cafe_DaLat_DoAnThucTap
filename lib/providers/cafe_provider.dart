import 'package:flutter/material.dart';
import '../data/models/cafe_model.dart';
import '../data/repositories/cafe_repository.dart';

class CafeProvider extends ChangeNotifier {
  final CafeRepository _repository = CafeRepository();

  List<CafeModel> cafes = [];
  List<CafeModel> filteredCafes = [];
  bool isLoading = false;

  Future<void> loadCafes() async {
    isLoading = true;
    notifyListeners();

    cafes = await _repository.getCafes();
    filteredCafes = [...cafes];

    isLoading = false;
    notifyListeners();
  }

  void search(String query) {
    final keyword = query.toLowerCase().trim();

    if (keyword.isEmpty) {
      filteredCafes = [...cafes];
    } else {
      filteredCafes = cafes.where((cafe) {
        return cafe.name.toLowerCase().contains(keyword) ||
            cafe.address.toLowerCase().contains(keyword) ||
            cafe.tags.any((tag) => tag.toLowerCase().contains(keyword));
      }).toList();
    }

    notifyListeners();
  }

  void applyFilters({
    double? minRating,
    bool? isOpen,
    String? tag,
  }) {
    filteredCafes = cafes.where((cafe) {
      final ratingOk = minRating == null || cafe.rating >= minRating;
      final openOk = isOpen == null || cafe.isOpen == isOpen;
      final tagOk = tag == null || tag.isEmpty || cafe.tags.contains(tag);

      return ratingOk && openOk && tagOk;
    }).toList();

    notifyListeners();
  }

  CafeModel? getCafeById(String id) {
    try {
      return cafes.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}