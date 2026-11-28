import 'package:cloud_firestore/cloud_firestore.dart';

class VideoRemoteDataSource {
  VideoRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static const String _collection = 'videos';

  Map<String, dynamic> _withId(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data() ?? const {});
    data['id'] = doc.id;
    return data;
  }

  /// Fetches videos. Filtering by chapter is done on the client because lecture
  /// documents store the chapter under either `chapterId` or `nodeId`.
  Future<List<Map<String, dynamic>>> fetchVideos({
    String? chapterId,
    DateTime? updatedAfter,
  }) async {
    Query<Map<String, dynamic>> query = _firestore.collection(_collection);
    if (updatedAfter != null) {
      query = query.where(
        'updatedAt',
        isGreaterThan: Timestamp.fromDate(updatedAfter.toUtc()),
      );
    }

    final snapshot = await query.get();
    final rows = snapshot.docs.map(_withId).toList();
    if (chapterId == null || chapterId.isEmpty) return rows;

    return rows
        .where((r) =>
            r['chapterId']?.toString() == chapterId ||
            r['nodeId']?.toString() == chapterId)
        .toList();
  }

  Future<Map<String, dynamic>?> fetchVideo(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (!doc.exists) return null;
    return _withId(doc);
  }
}
