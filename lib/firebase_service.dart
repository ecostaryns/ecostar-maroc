import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseService instance = FirebaseService._init();

  FirebaseService._init();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // إرسال البيانات إلى Firebase
  Future<void> syncData({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    await _firestore
        .collection(collection)
        .doc(documentId)
        .set({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // قراءة البيانات من Firebase
  Future<List<Map<String, dynamic>>> getData(
      String collection) async {
    final snapshot =
        await _firestore.collection(collection).get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // حذف البيانات
  Future<void> deleteData({
    required String collection,
    required String documentId,
  }) async {
    await _firestore
        .collection(collection)
        .doc(documentId)
        .delete();
  }
}
