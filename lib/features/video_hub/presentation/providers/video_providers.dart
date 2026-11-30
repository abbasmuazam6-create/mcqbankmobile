import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/web/youtube_utils.dart';
import '../../data/datasources/video_remote_ds.dart';

class FirestoreVideoItem {
  const FirestoreVideoItem({
    required this.id,
    required this.title,
    required this.chapterTitle,
    required this.videoUrl,
    required this.durationLabel,
  });

  final String id;
  final String title;
  final String chapterTitle;
  final String videoUrl;
  final String durationLabel;

  factory FirestoreVideoItem.fromMap(Map<String, dynamic> map) {
    final seconds =
        ((map['durationSeconds'] ?? map['durationSec']) as num?)?.toInt() ?? 0;
    final mins = seconds ~/ 60;
    final secs = (seconds % 60).toString().padLeft(2, '0');
    final duration = seconds > 0
        ? '$mins:$secs'
        : (map['duration'] ?? '').toString();

    return FirestoreVideoItem(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? 'Untitled Lecture').toString(),
      chapterTitle: (map['chapterTitle'] ?? map['subject'] ?? map['channel'] ?? 'General').toString(),
      videoUrl: videoUrlFromDoc(map),
      durationLabel: duration,
    );
  }
}

final videoRemoteDataSourceProvider = Provider<VideoRemoteDataSource>((ref) {
  return VideoRemoteDataSource(FirebaseFirestore.instance);
});

final firestoreVideosProvider =
FutureProvider.autoDispose.family<List<FirestoreVideoItem>, String?>(
      (ref, chapterId) async {
    final ds = ref.watch(videoRemoteDataSourceProvider);
    final rows = await ds.fetchVideos(chapterId: chapterId);
    return rows.map(FirestoreVideoItem.fromMap).toList();
  },
);