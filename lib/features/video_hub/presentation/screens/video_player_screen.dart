import '../../../mcq/presentation/widgets/start_session_sheet.dart';
import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../../../../core/web/youtube_utils.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';
import '../providers/video_providers.dart';
import '../widgets/timestamp_note_widget.dart';

class VideoPlayerScreen extends ConsumerStatefulWidget {
  const VideoPlayerScreen({super.key, required this.videoId});

  final String videoId;

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  db.Video? _video;
  VideoPlayerController? _controller;
  YoutubePlayerController? _yt;
  List<TimestampNote> _notes = [];
  double _playbackSpeed = 1.0;
  bool _audioOnlyMode = false;
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final database = ref.read(appDatabaseProvider);
    var row = await (database.select(database.videos)
      ..where((v) => v.id.equals(widget.videoId)))
        .getSingleOrNull();

    // Videos listed straight from Firestore may not have been synced yet, so
    // fetch the single document and cache it locally.
    if (row == null) {
      try {
        final remote = await ref
            .read(videoRemoteDataSourceProvider)
            .fetchVideo(widget.videoId);
        final url = remote == null ? '' : videoUrlFromDoc(remote);
        if (remote != null && url.isNotEmpty) {
          final seconds =
              ((remote['durationSec'] ?? remote['durationSeconds']) as num?)
                      ?.toInt() ??
                  0;
          await database.into(database.videos).insertOnConflictUpdate(
                db.VideosCompanion(
                  id: Value(widget.videoId),
                  title: Value((remote['title'] ?? 'Lecture').toString()),
                  nodeId: Value(
                    (remote['nodeId'] ?? remote['chapterId'] ?? '').toString(),
                  ),
                  videoUrl: Value(url),
                  durationSec: Value(seconds),
                ),
              );
          row = await (database.select(database.videos)
                ..where((v) => v.id.equals(widget.videoId)))
              .getSingleOrNull();
        }
      } catch (_) {
        // Offline or permission problem: fall through to the error below.
      }
    }

    if (row == null) {
      if (mounted) setState(() => _error = 'Video not found.');
      return;
    }

    final decodedNotes = (jsonDecode(row.notesJson) as List<dynamic>)
        .map((e) => TimestampNote.fromJson(e as Map<String, dynamic>))
        .toList();

    final ytId = parseYouTubeId(row.videoUrl);
    if (ytId != null) {
      final yt = YoutubePlayerController.fromVideoId(
        videoId: ytId,
        autoPlay: true,
        startSeconds: row.lastPositionSec.toDouble(),
        params: const YoutubePlayerParams(
          showFullscreenButton: true,
          strictRelatedVideos: true,
        ),
      );
      if (!mounted) {
        await yt.close();
        return;
      }
      setState(() {
        _video = row;
        _notes = decodedNotes;
        _yt = yt;
        _ready = true;
      });
      return;
    }

    final controller = VideoPlayerController.networkUrl(Uri.parse(row.videoUrl));
    try {
      await controller.initialize();
      if (row.lastPositionSec > 0) {
        await controller.seekTo(Duration(seconds: row.lastPositionSec));
      }
      await controller.play();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _video = row;
        _notes = decodedNotes;
        _controller = controller;
        _ready = true;
      });
    } catch (e) {
      await controller.dispose();
      if (mounted) setState(() => _error = 'Could not load video: $e');
    }
  }

  Future<void> _persistProgressAndNotes() async {
    final video = _video;
    final controller = _controller;
    final yt = _yt;
    if (video == null || (controller == null && yt == null)) return;

    final database = ref.read(appDatabaseProvider);
    var posSec = 0;
    if (controller != null) {
      posSec = controller.value.position.inSeconds;
    } else if (yt != null) {
      try {
        posSec = (await yt.currentTime).round();
      } catch (_) {}
    }

    await (database.update(database.videos)..where((v) => v.id.equals(video.id))).write(
      db.VideosCompanion(
        lastPositionSec: Value(posSec),
        notesJson: Value(jsonEncode(_notes.map((n) => n.toJson()).toList())),
      ),
    );
  }

  Future<void> _cycleSpeed() async {
    final controller = _controller;
    final yt = _yt;
    if (controller == null && yt == null) return;
    const speeds = [1.0, 1.25, 1.5, 2.0];
    final next = speeds[(speeds.indexOf(_playbackSpeed) + 1) % speeds.length];
    if (controller != null) {
      await controller.setPlaybackSpeed(next);
    } else {
      await yt!.setPlaybackRate(next);
    }
    setState(() => _playbackSpeed = next);
  }

  Future<void> _promptAddNote() async {
    final controller = _controller;
    final yt = _yt;
    if (controller == null && yt == null) return;
    var currentSec = 0;
    if (controller != null) {
      currentSec = controller.value.position.inSeconds;
    } else {
      try {
        currentSec = (await yt!.currentTime).round();
      } catch (_) {}
    }
    final textCtrl = TextEditingController();

    final savedText = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pin Timestamp Note'),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Key takeaway or formula...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, textCtrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    textCtrl.dispose();
    if (savedText == null || savedText.isEmpty) return;

    setState(() {
      _notes = [..._notes, TimestampNote(seconds: currentSec, text: savedText)];
    });
    await _persistProgressAndNotes();
  }

  @override
  void dispose() {
    _persistProgressAndNotes();
    _controller?.dispose();
    _yt?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      appBar: AppBar(
        title: Text(_video?.title ?? 'Lecture Player'),
        actions: [
          TextButton(
            onPressed: _cycleSpeed,
            child: Text('${_playbackSpeed}x'),
          ),
          IconButton(
            icon: Icon(_audioOnlyMode ? Icons.headphones : Icons.videocam_outlined),
            tooltip: 'Audio-only data saver',
            onPressed: () => setState(() => _audioOnlyMode = !_audioOnlyMode),
          ),
        ],
      ),
      body: _error != null
          ? Center(child: Text(_error!))
          : _yt != null
          ? _buildYoutubeBody(_yt!)
          : !_ready || controller == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_audioOnlyMode)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('Audio-Only Data-Saver Mode Active'),
                ),
              ),
            )
          else
            AspectRatio(
              aspectRatio: controller.value.aspectRatio > 0
                  ? controller.value.aspectRatio
                  : 16 / 9,
              child: VideoPlayer(controller),
            ),
          const SizedBox(height: 8),
          VideoProgressIndicator(controller, allowScrubbing: true),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                ),
                onPressed: () {
                  setState(() {
                    if (controller.value.isPlaying) {
                      controller.pause();
                    } else {
                      controller.play();
                    }
                  });
                },
              ),
              const Spacer(),
              if (_video != null && _video!.nodeId.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => startSession(
                    context,
                    nodeId: _video!.nodeId,
                    title: _video!.title,
                  ),
                  icon: const Icon(Icons.quiz_outlined),
                  label: const Text('Chapter MCQs'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TimestampNoteWidget(
            notes: _notes,
            onSeekToSeconds: (sec) =>
                controller.seekTo(Duration(seconds: sec)),
            onAddNote: _promptAddNote,
          ),
        ],
      ),
    );
  }

  void _seek(int sec) {
    final yt = _yt;
    if (yt != null) {
      yt.seekTo(seconds: sec.toDouble(), allowSeekAhead: true);
    } else {
      _controller?.seekTo(Duration(seconds: sec));
    }
  }

  Widget _buildYoutubeBody(YoutubePlayerController yt) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: YoutubePlayer(controller: yt, aspectRatio: 16 / 9),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Spacer(),
            if (_video != null && _video!.nodeId.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => startSession(
                  context,
                  nodeId: _video!.nodeId,
                  title: _video!.title,
                ),
                icon: const Icon(Icons.quiz_outlined),
                label: const Text('Chapter MCQs'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TimestampNoteWidget(
          notes: _notes,
          onSeekToSeconds: _seek,
          onAddNote: _promptAddNote,
        ),
      ],
    );
  }
}
