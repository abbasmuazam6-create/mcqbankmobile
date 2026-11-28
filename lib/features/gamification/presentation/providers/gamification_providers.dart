import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../domain/entities/player_stats.dart';

/// Live XP / level / streak / badges, recomputed whenever attempts change.
final playerStatsProvider = StreamProvider<PlayerStats>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database
      .select(database.attempts)
      .watch()
      .map((rows) => PlayerStats.fromAttempts(rows, DateTime.now()));
});
