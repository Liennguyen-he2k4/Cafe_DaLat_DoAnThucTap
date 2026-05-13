import 'package:equatable/equatable.dart';

class FilterState extends Equatable {
  final double? minRating;
  final bool? isOpen;
  final String selectedTag;

  const FilterState({
    this.minRating,
    this.isOpen,
    this.selectedTag = '',
  });

  FilterState copyWith({
    double? minRating,
    bool? isOpen,
    String? selectedTag,
    bool clearMinRating = false,
    bool clearIsOpen = false,
  }) {
    return FilterState(
      minRating: clearMinRating ? null : (minRating ?? this.minRating),
      isOpen: clearIsOpen ? null : (isOpen ?? this.isOpen),
      selectedTag: selectedTag ?? this.selectedTag,
    );
  }

  @override
  List<Object?> get props => [minRating, isOpen, selectedTag];
}
