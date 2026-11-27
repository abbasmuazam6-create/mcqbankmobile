import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';
import '../widgets/sync_queue_sheet.dart';

class _SyncDiagnostics {
  const _SyncDiagnostics({
    required this.nodeCount,
    required this.questionCount,
    required this.videoCount,
    required this.attemptCount,
    required this.queuedCount,
    required this.channels,
  });

  final int nodeCount;
  final int questionCount;
  final int videoCount;
  final int attemptCount;
  final int queuedCount;
  final List<db.SyncMetadataEntry> channels;
}

final syncDiagnosticsProvider = FutureProvider<_SyncDiagnostics>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final nodes = await database.select(database.curriculumNodes).get();
  final questions = await database.select(database.questions).get();
  final videos = await database.select(database.videos).get();
  final attempts = await database.select(database.attempts).get();
  final queue = await database.select(database.syncQueueItems).get();
  final meta = await database.select(database.syncMetadataEntries).get();

  return _SyncDiagnostics(
    nodeCount: nodes.length,
    questionCount: questions.length,
    videoCount: videos.length,
    attemptCount: attempts.length,
    queuedCount: queue.length,
    channels: meta,
  );
});

class ProfileSyncScreen extends ConsumerStatefulWidget {
  const ProfileSyncScreen({super.key});

  @override
  ConsumerState<ProfileSyncScreen> createState() => _ProfileSyncScreenState();
}

class _ProfileSyncScreenState extends ConsumerState<ProfileSyncScreen> {
  bool _syncing = false;

  Future<void> _runManualSync() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      await ref.read(syncEngineProvider).syncNow();
      ref.invalidate(syncDiagnosticsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sync completed')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sync failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  void _openQueueSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const SyncQueueSheet(),
    ).then((_) => ref.invalidate(syncDiagnosticsProvider));
  }

  @override
  Widget build(BuildContext context) {
    final diagAsync = ref.watch(syncDiagnosticsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Offline Sync')),
      body: diagAsync.when(
        data: (diag) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Offline Storage Cache',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text('Curriculum Nodes: ${diag.nodeCount}'),
                    Text('Cached MCQs: ${diag.questionCount}'),
                    Text('Cached Videos: ${diag.videoCount}'),
                    Text('Recorded Attempts: ${diag.attemptCount}'),
                    Text('Pending Sync Queue: ${diag.queuedCount}'),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _syncing ? null : _runManualSync,
                          icon: const Icon(Icons.sync),
                          label: Text(_syncing ? 'Syncing...' : 'Force Sync Now'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _openQueueSheet,
                          icon: const Icon(Icons.queue_outlined),
                          label: Text('Inspect Queue (${diag.queuedCount})'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.cloud_queue_outlined),
                title: const Text('Pending Sync Queue'),
                subtitle: Text('${diag.queuedCount} items queued for upload'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openQueueSheet,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bar_chart),
                title: const Text('Performance Analytics'),
                subtitle: const Text('View topic accuracy and weak areas'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/analytics'),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Delta Sync Channels',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (diag.channels.isEmpty)
              const Text('No delta sync checkpoints recorded yet.')
            else
              ...diag.channels.map(
                    (c) => Card(
                  child: ListTile(
                    title: Text(c.channel),
                    subtitle: Text(
                      c.lastSyncedAt?.toLocal().toString() ?? 'Never synced',
                    ),
                  ),
                ),
              ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}