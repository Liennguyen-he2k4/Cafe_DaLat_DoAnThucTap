import 'package:flutter/material.dart';

import '../data/models/cafe_model.dart';

class FavoriteProvider extends ChangeNotifier {
  final List<CafeModel> _favoriteCafes = [];

  List<CafeModel> get favoriteCafes => _favoriteCafes;

  bool isFavorite(String cafeId) {
    return _favoriteCafes.any((cafe) => cafe.id == cafeId);
  }

  void toggleFavorite(CafeModel cafe) {
    if (isFavorite(cafe.id)) {
      _favoriteCafes.removeWhere((item) => item.id == cafe.id);
    } else {
      _favoriteCafes.add(cafe);
    }

    notifyListeners();
  }
}