import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import '../data/repositories/user_repository.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final UserRepository _userRepo = UserRepository();

  User? user;
  bool isLoading = true;
  String? error;

  AuthProvider() {
    // Lấy user hiện tại ngay khi khởi động
    user = _auth.currentUser;
    isLoading = false;

    // Lắng nghe thay đổi trạng thái auth realtime
    _auth.authStateChanges().listen((User? firebaseUser) async {
      user = firebaseUser;
      if (user != null) {
        // Tự động tạo document users nếu chưa có
        await _userRepo.createUserIfNeeded(user!.uid, user!.email ?? '');
      }
      isLoading = false;
      notifyListeners();
    });
  }

  /// UID của user hiện tại — dùng để lưu review trên Firestore
  String? get userId => user?.uid;

  bool get isLoggedIn => user != null;

  Future<bool> login(String email, String password) async {
    try {
      error = null;
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        await _userRepo.createUserIfNeeded(credential.user!.uid, email);
      }
      return true;
    } on FirebaseAuthException catch (e) {
      error = _mapError(e);
      notifyListeners();
      return false;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password) async {
    try {
      error = null;
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        await _userRepo.createUserIfNeeded(credential.user!.uid, email);
      }
      return true;
    } on FirebaseAuthException catch (e) {
      error = _mapError(e);
      notifyListeners();
      return false;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String displayName,
    required String phone,
    String? photoUrl,
    String? newPassword,
  }) async {
    try {
      error = null;

      if (user == null) {
        error = 'Bạn chưa đăng nhập';
        notifyListeners();
        return false;
      }

      // Cập nhật displayName
      if (displayName.trim().isNotEmpty) {
        await user!.updateDisplayName(displayName.trim());
      }

      // Cập nhật photoURL
      if (photoUrl != null && photoUrl.trim().isNotEmpty) {
        await user!.updatePhotoURL(photoUrl.trim());
      }

      // Đổi mật khẩu
      if (newPassword != null && newPassword.trim().isNotEmpty) {
        await user!.updatePassword(newPassword.trim());
      }

      // Reload để lấy thông tin mới nhất
      await user!.reload();
      user = _auth.currentUser;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      error = _mapError(e);
      notifyListeners();
      return false;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Tiện ích: lấy displayName
  String get displayName => user?.displayName ?? '';

  /// Tiện ích: lấy photoUrl
  String get photoUrl => user?.photoURL ?? '';

  /// Tên gợi ý từ email (trước dấu @), viết hoa chữ đầu
  String get suggestedName {
    final name = displayName.trim();
    if (name.isNotEmpty) return name;

    final email = user?.email ?? '';
    if (email.isEmpty) return '';

    final localPart = email.split('@').first;
    // Chuyển dấu . hoặc _ thành khoảng trắng, capitalize
    final words = localPart
        .replaceAll(RegExp(r'[._]'), ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .toList();
    return words.join(' ');
  }

  /// Upload ảnh đại diện từ bytes và cập nhật photoURL trên Firebase Auth
  Future<bool> updatePhotoFromBytes(Uint8List bytes, String fileName) async {
    try {
      error = null;
      if (user == null) {
        error = 'Bạn chưa đăng nhập';
        notifyListeners();
        return false;
      }

      final ref = _storage.ref('avatars/${user!.uid}/$fileName');
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      final url = await ref.getDownloadURL();

      await user!.updatePhotoURL(url);
      await user!.reload();
      user = _auth.currentUser;
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Không thể cập nhật ảnh: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Map Firebase error code sang tiếng Việt
  String _mapError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Tài khoản không tồn tại';
      case 'wrong-password':
        return 'Sai mật khẩu';
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không đúng';
      case 'email-already-in-use':
        return 'Email này đã được sử dụng';
      case 'weak-password':
        return 'Mật khẩu phải có ít nhất 6 ký tự';
      case 'invalid-email':
        return 'Email không hợp lệ';
      case 'too-many-requests':
        return 'Quá nhiều lần thử, vui lòng thử lại sau';
      case 'requires-recent-login':
        return 'Vui lòng đăng nhập lại để thực hiện thao tác này';
      case 'network-request-failed':
        return 'Lỗi kết nối mạng';
      default:
        return e.message ?? 'Đã có lỗi xảy ra';
    }
  }
}