import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../gamification/domain/entities/player_stats.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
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

final syncDiagnosticsProvider =
    FutureProvider.autoDispose<_SyncDiagnostics>((ref) async {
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

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Unsynced progress stays on this device until you sign in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(signOutUseCaseProvider)();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(authStateChangesProvider).valueOrNull;
    final statsAsync = ref.watch(playerStatsProvider);
    final diagAsync = ref.watch(syncDiagnosticsProvider);
    final themeMode = ref.watch(dashboardThemeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          _ProfileHeader(
            name: (user?.name ?? '').trim(),
            email: user?.email ?? '',
            stats: statsAsync.valueOrNull,
          ),
          const SizedBox(height: 20),
          if (statsAsync.valueOrNull != null) ...[
            _StatsRow(stats: statsAsync.valueOrNull!),
            const SizedBox(height: 24),
            SectionHeader(
              title:
                  'Badges · ${statsAsync.valueOrNull!.earnedBadges}/${statsAsync.valueOrNull!.badges.length}',
            ),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.82,
              children: [
                for (final b in statsAsync.valueOrNull!.badges) _BadgeTile(badge: b),
              ],
            ),
            const SizedBox(height: 24),
          ],
          const SectionHeader(title: 'Your tools'),
          Card(
            child: Column(
              children: [
                _LinkTile(
                  icon: Icons.insights_outlined,
                  title: 'My progress',
                  subtitle: 'Accuracy and weak topics',
                  onTap: () => context.push('/analytics'),
                ),
                const Divider(height: 1),
                _LinkTile(
                  icon: Icons.psychology_alt_outlined,
                  title: 'Mistake bank',
                  subtitle: 'Review what you got wrong',
                  onTap: () => context.push('/study/mistakes'),
                ),
                const Divider(height: 1),
                _LinkTile(
                  icon: Icons.bookmarks_outlined,
                  title: 'My vault',
                  subtitle: 'Bookmarks and your own cards',
                  onTap: () => context.push(AppRoutes.mcqVault),
                ),
                const Divider(height: 1),
                _LinkTile(
                  icon: Icons.menu_book_outlined,
                  title: 'Formula notes',
                  subtitle: 'Quick-reference notes',
                  onTap: () => context.push(AppRoutes.notes),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Settings'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined),
                  title: const Text('Dark mode'),
                  value: isDark,
                  onChanged: (v) => ref.read(dashboardThemeModeProvider.notifier).state =
                      v ? ThemeMode.dark : ThemeMode.light,
                ),
                const Divider(height: 1),
                diagAsync.when(
                  data: (diag) => ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading: const Icon(Icons.cloud_sync_outlined),
                    title: const Text('Sync & offline storage'),
                    subtitle: Text(
                      diag.queuedCount == 0
                          ? 'Everything is backed up'
                          : '${diag.queuedCount} change${diag.queuedCount == 1 ? '' : 's'} waiting to upload',
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow('Topics downloaded', '${diag.nodeCount}'),
                      _InfoRow('Questions offline', '${diag.questionCount}'),
                      _InfoRow('Videos', '${diag.videoCount}'),
                      _InfoRow('Answers recorded', '${diag.attemptCount}'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 44),
                            ),
                            onPressed: _syncing ? null : _runManualSync,
                            icon: const Icon(Icons.sync),
                            label: Text(_syncing ? 'Syncing…' : 'Sync now'),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                            ),
                            onPressed: _openQueueSheet,
                            icon: const Icon(Icons.queue_outlined),
                            label: Text('Upload queue (${diag.queuedCount})'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(16),
                    child: LinearProgressIndicator(),
                  ),
                  error: (e, _) => ListTile(title: Text('Error: $e')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
            ),
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.stats,
  });

  final String name;
  final String email;
  final PlayerStats? stats;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty
        ? name[0].toUpperCase()
        : (email.isNotEmpty ? email[0].toUpperCase() : 'S');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.brand, AppColors.brandDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Student' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (stats != null) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Level ${stats!.level} · ${stats!.title}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${stats!.xp} XP',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: stats!.levelProgress,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${stats!.xpForNextLevel - stats!.xpIntoLevel} XP to level ${stats!.level + 1}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, Color color, String value, String label) {
      return Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(icon, color: color),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(Icons.local_fire_department, AppColors.warning,
            '${stats.streakDays}', 'Day streak'),
        const SizedBox(width: 10),
        tile(Icons.task_alt, AppColors.success, '${stats.totalAttempts}', 'Answered'),
        const SizedBox(width: 10),
        tile(Icons.gps_fixed, AppColors.brand,
            '${stats.accuracy.toStringAsFixed(0)}%', 'Accuracy'),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});

  final PlayerBadge badge;

  static const _icons = {
    'first_steps': Icons.flag_rounded,
    'warm_up': Icons.directions_run_rounded,
    'century': Icons.military_tech_rounded,
    'on_fire': Icons.local_fire_department_rounded,
    'week_warrior': Icons.emoji_events_rounded,
    'sharpshooter': Icons.gps_fixed_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final earned = badge.earned;
    final color = earned ? AppColors.warning : scheme.outline;

    return Tooltip(
      message: badge.description,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: earned ? 0.16 : 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  earned ? (_icons[badge.id] ?? Icons.star_rounded) : Icons.lock_outline,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                badge.title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: earned ? null : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              if (!earned)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: badge.fraction,
                    minHeight: 4,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                )
              else
                Text(
                  'Earned',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: scheme.primaryContainer,
        child: Icon(icon, color: scheme.onPrimaryContainer, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
      onTap: onTap,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
