import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/empty_state.dart';

final bookmarkedQuestionsProvider = StreamProvider<List<Question>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.questions)..where((q) => q.isBookmarked.equals(true)))
      .watch();
});

final customMcqsProvider = FutureProvider<List<CustomMcq>>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final rows = await db.select(db.customMcqs).get();
  // 'Formula Notes' cards belong to the notes screen, not the flashcard vault.
  return rows.where((c) => c.deckName != 'Formula Notes').toList();
});

class VaultScreen extends ConsumerWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(bookmarkedQuestionsProvider);
    final customAsync = ref.watch(customMcqsProvider);
    final scheme = Theme.of(context).colorScheme;

    Future<void> createCard() async {
      final created = await context.push<bool>(AppRoutes.customMcqCreator);
      if (created == true) ref.invalidate(customMcqsProvider);
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My vault'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Bookmarks'),
              Tab(text: 'My cards'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: createCard,
          icon: const Icon(Icons.add),
          label: const Text('New card'),
        ),
        body: TabBarView(
          children: [
            bookmarksAsync.when(
              data: (items) => items.isEmpty
                  ? const EmptyState(
                      icon: Icons.bookmark_border,
                      title: 'No bookmarks yet',
                      message:
                          'Tap the bookmark icon while practicing to save hard questions here.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final q = items[i];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppColors.warning.withValues(alpha: 0.15),
                              child: const Icon(
                                Icons.bookmark,
                                color: AppColors.warning,
                              ),
                            ),
                            title: Text(
                              q.prompt,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(q.bookmarkFolder ?? 'Saved for revision'),
                          ),
                        );
                      },
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
            customAsync.when(
              data: (items) => items.isEmpty
                  ? EmptyState(
                      icon: Icons.style_outlined,
                      title: 'Make your own flashcards',
                      message:
                          'Write your own MCQs for tricky facts. They work offline and sync to your account.',
                      actionLabel: 'Create first card',
                      onAction: createCard,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final c = items[i];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: scheme.primaryContainer,
                              child: Icon(
                                Icons.style_outlined,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            title: Text(
                              c.prompt,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text('${c.deckName} · ${c.subject}'),
                            trailing: Tooltip(
                              message: c.isSynced ? 'Synced' : 'Waiting to sync',
                              child: Icon(
                                c.isSynced
                                    ? Icons.cloud_done_outlined
                                    : Icons.cloud_upload_outlined,
                                size: 20,
                                color: c.isSynced
                                    ? AppColors.success
                                    : scheme.onSurfaceVariant,
                              ),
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
