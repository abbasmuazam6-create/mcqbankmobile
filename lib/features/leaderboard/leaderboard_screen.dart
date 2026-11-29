import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../core/providers/core_providers.dart';
import '../../core/web/web_progress_service.dart';
import '../../core/widgets/empty_state.dart';

class LeaderRow {
  const LeaderRow({
    required this.id,
    required this.name,
    required this.score,
    required this.tests,
    required this.answered,
    required this.correct,
  });

  final String id;
  final String name;
  final int score;
  final int tests;
  final int answered;
  final int correct;

  int get accuracy => answered == 0 ? 0 : (correct * 100 / answered).round();
}

/// Same data and rules as the web leaderboard: `leaderboard/{uid}` documents,
/// ranked by `weekPoints` (this week) or `points` (all time).
final leaderboardProvider =
    FutureProvider.autoDispose.family<List<LeaderRow>, bool>((ref, weekly) async {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final field = weekly ? 'weekPoints' : 'points';
  final snap = await firestore
      .collection('leaderboard')
      .orderBy(field, descending: true)
      .limit(100)
      .get();

  final wk = weekKey();
  int asInt(dynamic v) => v is num ? v.toInt() : 0;

  final rows = <LeaderRow>[];
  for (final d in snap.docs) {
    final data = d.data();
    if (weekly && data['weekKey'] != wk) continue;
    final score = asInt(data[field]);
    if (score <= 0) continue;
    rows.add(
      LeaderRow(
        id: d.id,
        name: (data['name'] ?? 'Student').toString(),
        score: score,
        tests: asInt(data['tests']),
        answered: asInt(data['answered']),
        correct: asInt(data['correct']),
      ),
    );
  }
  return rows.take(50).toList();
});

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  bool _weekly = true;

  static const _medals = [
    Color(0xFFF59E0B),
    Color(0xFF94A3B8),
    Color(0xFFC2763B),
  ];

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(leaderboardProvider(_weekly));
    final me = ref.watch(currentUserIdProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(leaderboardProvider(_weekly)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('This week')),
                ButtonSegment(value: false, label: Text('All time')),
              ],
              selected: {_weekly},
              onSelectionChanged: (s) => setState(() => _weekly = s.first),
            ),
          ),
          Text(
            '10 points for every correct answer',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'Could not load the leaderboard',
                message: 'Check your connection and try again.',
                actionLabel: 'Try again',
                onAction: () => ref.invalidate(leaderboardProvider(_weekly)),
              ),
              data: (rows) {
                if (rows.isEmpty) {
                  return EmptyState(
                    icon: Icons.emoji_events_outlined,
                    title: 'Nobody has scored ${_weekly ? 'this week' : 'yet'}',
                    message:
                        'Finish a practice or test to take the first spot!',
                  );
                }
                final mine = rows.indexWhere((r) => r.id == me);
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(leaderboardProvider(_weekly));
                    await ref.read(leaderboardProvider(_weekly).future);
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      _Podium(rows: rows.take(3).toList(), me: me),
                      const SizedBox(height: 16),
                      for (var i = 3; i < rows.length; i++)
                        _RankTile(rank: i + 1, row: rows[i], isMe: rows[i].id == me),
                      const SizedBox(height: 12),
                      Text(
                        mine < 0
                            ? "You're not on the board yet. Finish a test to appear here."
                            : "You're ranked #${mine + 1} of ${rows.length}.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.rows, required this.me});

  final List<LeaderRow> rows;
  final String me;

  @override
  Widget build(BuildContext context) {
    // Display order: 2nd, 1st, 3rd.
    final order = [1, 0, 2].where((i) => i < rows.length).toList();
    const heights = [96.0, 72.0, 56.0];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final i in order)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (i == 0) const Text('👑', style: TextStyle(fontSize: 24)),
                  CircleAvatar(
                    radius: i == 0 ? 30 : 24,
                    backgroundColor:
                        _LeaderboardScreenState._medals[i].withValues(alpha: 0.2),
                    child: Text(
                      rows[i].name.trim().isEmpty
                          ? 'S'
                          : rows[i].name.trim()[0].toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: i == 0 ? 22 : 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    rows[i].id == me ? '${rows[i].name} (you)' : rows[i].name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text('${rows[i].score} pts'),
                  const SizedBox(height: 6),
                  Container(
                    height: heights[i],
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _LeaderboardScreenState._medals[i]
                          .withValues(alpha: 0.85),
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _RankTile extends StatelessWidget {
  const _RankTile({required this.rank, required this.row, required this.isMe});

  final int rank;
  final LeaderRow row;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        color: isMe ? scheme.primaryContainer.withValues(alpha: 0.6) : null,
        child: ListTile(
          leading: SizedBox(
            width: 70,
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '$rank',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.brand.withValues(alpha: 0.15),
                  child: Text(
                    row.name.trim().isEmpty ? 'S' : row.name.trim()[0].toUpperCase(),
                  ),
                ),
              ],
            ),
          ),
          title: Text(
            isMe ? '${row.name} (you)' : row.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text('${row.tests} tests · ${row.accuracy}% accuracy'),
          trailing: Text(
            '${row.score}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
        ),
      ),
    );
  }
}
