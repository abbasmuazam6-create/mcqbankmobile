import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/web/youtube_utils.dart';
import '../../../../core/widgets/empty_state.dart';
import '../providers/video_providers.dart';

class VideoListScreen extends ConsumerWidget {
  const VideoListScreen({super.key, this.chapterId});

  final String? chapterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(firestoreVideosProvider(chapterId));
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Video lectures'),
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
            return const EmptyState(
              icon: Icons.video_library_outlined,
              title: 'No lectures yet',
              message: 'New video lectures will show up here as they are added.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(firestoreVideosProvider(chapterId));
              await ref.read(firestoreVideosProvider(chapterId).future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: videos.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final video = videos[index];
                final color = AppColors.forIndex(index);
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => context.push(
                      '${AppRoutes.videoPlayer}?videoId=${Uri.encodeComponent(video.id)}',
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 96,
                            height: 56,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (parseYouTubeId(video.videoUrl) != null)
                                  Image.network(
                                    'https://img.youtube.com/vi/${parseYouTubeId(video.videoUrl)}/mqdefault.jpg',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const SizedBox.shrink(),
                                  ),
                                Center(
                                  child: Icon(
                                    Icons.play_circle_fill_rounded,
                                    color: parseYouTubeId(video.videoUrl) != null
                                        ? Colors.white
                                        : color,
                                    size: 32,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  video.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  video.durationLabel.isEmpty
                                      ? video.chapterTitle
                                      : '${video.chapterTitle} · ${video.durationLabel}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => EmptyState(
          icon: Icons.wifi_off_rounded,
          title: 'Could not load videos',
          message: 'Check your internet connection and try again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(firestoreVideosProvider(chapterId)),
        ),
      ),
    );
  }
}
