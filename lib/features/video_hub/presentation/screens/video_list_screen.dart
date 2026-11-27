import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../providers/video_providers.dart';

class VideoListScreen extends ConsumerWidget {
  const VideoListScreen({super.key, this.chapterId});

  final String? chapterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(firestoreVideosProvider(chapterId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Lectures'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh videos',
            onPressed: () => ref.invalidate(firestoreVideosProvider(chapterId)),
          ),
        ],
      ),
      body: videosAsync.when(
        data: (videos) {
          if (videos.isEmpty) {
            return const Center(
              child: Text('No videos found in Firestore yet.'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(firestoreVideosProvider(chapterId));
              await ref.read(firestoreVideosProvider(chapterId).future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: videos.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final video = videos[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.play_circle_outline),
                    title: Text(video.title),
                    subtitle: Text(
                      video.durationLabel.isEmpty
                          ? video.chapterTitle
                          : '${video.chapterTitle} · ${video.durationLabel}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(
                      '${AppRoutes.videoPlayer}?videoId=${Uri.encodeComponent(video.id)}',
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Failed to load videos: $err')),
      ),
    );
  }
}