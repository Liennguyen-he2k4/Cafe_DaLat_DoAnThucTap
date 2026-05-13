import 'package:equatable/equatable.dart';
import '../../data/models/cafe_model.dart';

enum CafeStatus { initial, loading, loaded, error }

class CafeState extends Equatable {
  final CafeStatus status;
  final List<CafeModel> cafes;
  final List<CafeModel> filteredCafes;
  final String? errorMessage;

  const CafeState({
    this.status = CafeStatus.initial,
    this.cafes = const [],
    this.filteredCafes = const [],
    this.errorMessage,
  });

  bool get isLoading => status == CafeStatus.loading;

  CafeState copyWith({
    CafeStatus? status,
    List<CafeModel>? cafes,
    List<CafeModel>? filteredCafes,
    String? errorMessage,
  }) {
    return CafeState(
      status: status ?? this.status,
      cafes: cafes ?? this.cafes,
      filteredCafes: filteredCafes ?? this.filteredCafes,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, cafes, filteredCafes, errorMessage];
}
