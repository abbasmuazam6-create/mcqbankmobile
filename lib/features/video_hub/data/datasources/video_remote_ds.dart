import 'package:cloud_firestore/cloud_firestore.dart';

class VideoRemoteDataSource {
  VideoRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static const String _collection = 'videos';

  Future<List<dynamic>> fetchVideos({
    String? chapterId,
    DateTime? updatedAfter,
  }) async {
    var query = _firestore.collection(_collection).where('id', isNotEqualTo: '');

    if (chapterId != null && chapterId.isNotEmpty) {
      query = query.where('chapterId', isEqualTo: chapterId);
    }

    if (updatedAfter != null) {
      query = query.where(
        'updatedAt',
        isGreaterThan: Timestamp.fromDate(updatedAfter.toUtc()),
      );
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] ??= doc.id;
      return data;
    }).toList();
  }
}