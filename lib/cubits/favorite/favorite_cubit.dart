import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/cafe_model.dart';
import '../../data/repositories/cafe_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'favorite_state.dart';

class FavoriteCubit extends Cubit<FavoriteState> {
  final UserRepository _userRepository = UserRepository();
  final CafeRepository _cafeRepository = CafeRepository();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  FavoriteCubit() : super(const FavoriteState()) {
    // Tự động load danh sách yêu thích khi user đăng nhập
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        loadFavorites(user.uid);
      } else {
        emit(const FavoriteState(favoriteCafes: []));
      }
    });
  }

  Future<void> loadFavorites(String uid) async {
    final favoriteIds = await _userRepository.getFavoriteIds(uid);
    final List<CafeModel> cafes = [];
    
    // Fetch chi tiết từng quán dựa trên ID
    for (var id in favoriteIds) {
      final cafe = await _cafeRepository.getCafeById(id);
      if (cafe != null) {
        cafes.add(cafe);
      }
    }
    emit(state.copyWith(favoriteCafes: cafes));
  }

  bool isFavorite(String cafeId) => state.isFavorite(cafeId);

  Future<void> toggleFavorite(CafeModel cafe) async {
    final user = _auth.currentUser;
    if (user == null) {
      print('Vui lòng đăng nhập để lưu quán!');
      return;
    }

    final isCurrentlyFavorite = state.isFavorite(cafe.id);
    final current = List<CafeModel>.from(state.favoriteCafes);

    // Cập nhật giao diện mượt mà lập tức (Optimistic UI update)
    if (isCurrentlyFavorite) {
      current.removeWhere((item) => item.id == cafe.id);
    } else {
      current.add(cafe);
    }
    emit(state.copyWith(favoriteCafes: current));

    // Đẩy dữ liệu lên collection 'users' ở background
    await _userRepository.toggleFavorite(user.uid, cafe.id, !isCurrentlyFavorite);
  }
}
