import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';

final pendingQueueStreamProvider = StreamProvider<List<db.SyncQueueItem>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.select(database.syncQueueItems).watch();
});

class SyncQueueSheet extends ConsumerWidget {
  const SyncQueueSheet({super.key});

  Future<void> _removeQueueItem(WidgetRef ref, db.SyncQueueItem item) async {
    final database = ref.read(appDatabaseProvider);
    await (database.delete(database.syncQueueItems)
      ..where(
            (t) => t.entityId.equals(item.entityId),
      ))
        .go();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queueAsync = ref.watch(pendingQueueStreamProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Offline Sync Queue',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton.icon(
                  onPressed: () => ref.read(syncEngineProvider).syncNow(),
                  icon: const Icon(Icons.sync),
                  label: const Text('Flush Now'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: queueAsync.when(
                data: (items) => items.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('Queue is empty. All synced.')),
                )
                    : ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      dense: true,
                      title: Text('${item.entityType} · ${item.operation}'),
                      subtitle: Text(
                        'Entity: ${item.entityId} · Retries: ${item.retryCount}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () => _removeQueueItem(ref, item),
                      ),
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}