import 'package:flutter/material.dart';

class FilterProvider extends ChangeNotifier {
  double? minRating;
  bool? isOpen;
  String selectedTag = '';

  void setMinRating(double? value) {
    minRating = value;
    notifyListeners();
  }

  void setIsOpen(bool? value) {
    isOpen = value;
    notifyListeners();
  }

  void setTag(String value) {
    selectedTag = value;
    notifyListeners();
  }

  void clear() {
    minRating = null;
    isOpen = null;
    selectedTag = '';
    notifyListeners();
  }
}