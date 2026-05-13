import 'package:equatable/equatable.dart';
import '../../data/models/cafe_model.dart';

class FavoriteState extends Equatable {
  final List<CafeModel> favoriteCafes;

  const FavoriteState({this.favoriteCafes = const []});

  bool isFavorite(String cafeId) =>
      favoriteCafes.any((cafe) => cafe.id == cafeId);

  FavoriteState copyWith({List<CafeModel>? favoriteCafes}) {
    return FavoriteState(
      favoriteCafes: favoriteCafes ?? this.favoriteCafes,
    );
  }

  @override
  List<Object?> get props => [favoriteCafes];
}
