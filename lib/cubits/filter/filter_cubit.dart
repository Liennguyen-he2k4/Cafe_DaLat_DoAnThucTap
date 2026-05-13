import 'package:flutter_bloc/flutter_bloc.dart';
import 'filter_state.dart';

class FilterCubit extends Cubit<FilterState> {
  FilterCubit() : super(const FilterState());

  void setMinRating(double? value) =>
      emit(state.copyWith(minRating: value, clearMinRating: value == null));

  void setIsOpen(bool? value) =>
      emit(state.copyWith(isOpen: value, clearIsOpen: value == null));

  void setTag(String value) => emit(state.copyWith(selectedTag: value));

  void clear() => emit(const FilterState());
}
