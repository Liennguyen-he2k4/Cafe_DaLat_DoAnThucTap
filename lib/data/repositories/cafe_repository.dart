import 'package:cloud_firestore/cloud_firestore.dart';
import '../dummy/dummy_cafes.dart';
import '../models/cafe_model.dart';

class CafeRepository {
  final _firestore = FirebaseFirestore.instance;

  /// Lấy danh sách cafe từ Firestore collection "cafes"
  Future<List<CafeModel>> getCafes() async {
    try {
      final snapshot = await _firestore
          .collection('Cafe')
          .get();

      if (snapshot.docs.isEmpty) return dummyCafes;

      return snapshot.docs
          .map((doc) => CafeModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Lỗi load cafes: $e');
      return dummyCafes;
    }
  }

  /// Upload toàn bộ dummy cafes lên Firestore (chạy 1 lần)
  Future<void> seedCafes() async {
    final batch = _firestore.batch();

    for (final cafe in dummyCafes) {
      final docRef = _firestore.collection('cafes').doc(cafe.id);
      batch.set(docRef, cafe.toMap());
    }

    await batch.commit();
  }

  /// Lấy 1 cafe theo ID
  Future<CafeModel?> getCafeById(String id) async {
    try {
      final doc = await _firestore.collection('cafes').doc(id).get();
      if (!doc.exists) return null;
      return CafeModel.fromMap(doc.data()!, doc.id);
    } catch (_) {
      return null;
    }
  }
}