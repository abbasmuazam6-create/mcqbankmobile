import 'package:cloud_firestore/cloud_firestore.dart';

class McqRemoteDataSource {
  McqRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static const String _collection = 'questions';

  Future<List<dynamic>> fetchQuestions({DateTime? updatedAfter}) async {
    final col = _firestore.collection(_collection);
    final snapshot = updatedAfter != null
        ? await col
        .where(
      'updatedAt',
      isGreaterThan: Timestamp.fromDate(updatedAfter.toUtc()),
    )
        .get()
        : await col.get();

    return snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] ??= doc.id;
      return data;
    }).toList();
  }
}