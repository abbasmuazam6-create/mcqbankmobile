import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/providers/core_providers.dart';

final bookmarkedQuestionsProvider = FutureProvider<List<Question>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.questions)..where((q) => q.isBookmarked.equals(true))).get();
});

final customMcqsProvider = FutureProvider<List<CustomMcq>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.customMcqs).get();
});

class VaultScreen extends ConsumerWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(bookmarkedQuestionsProvider);
    final customAsync = ref.watch(customMcqsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Offline MCQ Vault'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Bookmarked'),
              Tab(text: 'My Custom Decks'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final created = await context.push<bool>(AppRoutes.customMcqCreator);
            if (created == true) {
              ref.invalidate(customMcqsProvider);
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('New MCQ'),
        ),
        body: TabBarView(
          children: [
            bookmarksAsync.when(
              data: (items) => items.isEmpty
                  ? const Center(child: Text('No bookmarked MCQs yet.'))
                  : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final q = items[i];
                  return Card(
                    child: ListTile(
                      title: Text(q.prompt, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(q.bookmarkFolder ?? 'Saved Revision'),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
            customAsync.when(
              data: (items) => items.isEmpty
                  ? const Center(child: Text('Tap "New MCQ" to create your first card.'))
                  : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final c = items[i];
                  return Card(
                    child: ListTile(
                      title: Text(c.prompt, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${c.deckName} · ${c.subject}'),
                      trailing: Icon(
                        c.isSynced ? Icons.cloud_done_outlined : Icons.cloud_off,
                        size: 18,
                      ),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ],
        ),
      ),
    );
  }
}