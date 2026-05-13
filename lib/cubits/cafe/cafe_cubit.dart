import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/cafe_model.dart';
import '../../data/repositories/cafe_repository.dart';
import 'cafe_state.dart';

class CafeCubit extends Cubit<CafeState> {
  final CafeRepository _repository = CafeRepository();

  CafeCubit() : super(const CafeState());

  Future<void> loadCafes() async {
    emit(state.copyWith(status: CafeStatus.loading));

    try {
      final cafes = await _repository.getCafes();
      emit(state.copyWith(
        status: CafeStatus.loaded,
        cafes: cafes,
        filteredCafes: cafes,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CafeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void search(String query) {
    final keyword = query.toLowerCase().trim();

    if (keyword.isEmpty) {
      emit(state.copyWith(filteredCafes: state.cafes));
    } else {
      final filtered = state.cafes.where((cafe) {
        return cafe.name.toLowerCase().contains(keyword) ||
            cafe.address.toLowerCase().contains(keyword) ||
            cafe.tags.any((tag) => tag.toLowerCase().contains(keyword));
      }).toList();
      emit(state.copyWith(filteredCafes: filtered));
    }
  }

  void applyFilters({
    double? minRating,
    bool? isOpen,
    String? tag,
  }) {
    final filtered = state.cafes.where((cafe) {
      final ratingOk = minRating == null || cafe.rating >= minRating;
      final openOk = isOpen == null || cafe.isOpen == isOpen;
      final tagOk = tag == null || tag.isEmpty || cafe.tags.contains(tag);
      return ratingOk && openOk && tagOk;
    }).toList();

    emit(state.copyWith(filteredCafes: filtered));
  }

  CafeModel? getCafeById(String id) {
    try {
      return state.cafes.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Upload toàn bộ dummy cafes lên Firestore (chạy 1 lần duy nhất)
  Future<void> seedCafes() async {
    try {
      await _repository.seedCafes();
      // Sau khi seed xong, reload lại từ Firestore
      await loadCafes();
    } catch (e) {
      emit(state.copyWith(
        status: CafeStatus.error,
        errorMessage: 'Seed failed: $e',
      ));
    }
  }
}
