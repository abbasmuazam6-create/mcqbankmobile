import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/core_providers.dart';

class FocusTimerScreen extends ConsumerStatefulWidget {
  const FocusTimerScreen({super.key, this.initialMinutes = 25});

  final int initialMinutes;

  @override
  ConsumerState<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends ConsumerState<FocusTimerScreen> {
  final TextEditingController _topicCtrl =
  TextEditingController(text: 'Focused Revision');
  late int _selectedMinutes;
  late int _remainingSeconds;
  bool _running = false;
  bool _logged = false;
  Timer? _timer;
  late DateTime _sessionStartedAt;

  @override
  void initState() {
    super.initState();
    _selectedMinutes = widget.initialMinutes;
    _remainingSeconds = _selectedMinutes * 60;
    _sessionStartedAt = DateTime.now().toUtc();
  }

  void _setPreset(int minutes) {
    if (_running) return;
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
      _logged = false;
    });
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    if (!_logged) {
      _sessionStartedAt = DateTime.now().toUtc();
    }

    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _running = false;
        });
        _logCompletedSession();
      } else {
        setState(() => _remainingSeconds -= 1);
      }
    });
  }

  Future<void> _logCompletedSession() async {
    if (_logged) return;
    _logged = true;

    final database = ref.read(appDatabaseProvider);
    final syncQueue = ref.read(syncQueueProvider);
    final id = 'focus_${DateTime.now().microsecondsSinceEpoch}';
    final endAt = DateTime.now().toUtc();
    final startAt = _sessionStartedAt.isBefore(endAt)
        ? _sessionStartedAt
        : endAt.subtract(Duration(minutes: _selectedMinutes));
    final title = _topicCtrl.text.trim().isEmpty
        ? 'Focus Session ($_selectedMinutes min)'
        : _topicCtrl.text.trim();

    await database.transaction(() async {
      await database.into(database.studyBlocks).insert(
        db.StudyBlocksCompanion.insert(
          id: id,
          title: title,
          startAt: startAt,
          endAt: endAt,
          actionType: 'focus',
          actionTargetId: 'focus_timer',
          updatedAt: endAt,
          isSynced: const Value(false),
        ),
      );

      await syncQueue.enqueue(
        entityType: 'study_block',
        entityId: id,
        operation: 'upsert',
        payloadJson: jsonEncode({
          'id': id,
          'title': title,
          'start_at': startAt.toIso8601String(),
          'end_at': endAt.toIso8601String(),
          'action_type': 'focus',
          'action_target_id': 'focus_timer',
          'updated_at': endAt.toIso8601String(),
        }),
      );
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Focus session saved to Study Planner & queue')),
    );
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _logged = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _topicCtrl.dispose();
    super.dispose();
  }

  String _formatClock(int totalSec) {
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final totalSec = (_selectedMinutes * 60).clamp(1, 999999);
    final progress = (_remainingSeconds / totalSec).clamp(0.0, 1.0);
    final finished = _remainingSeconds == 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Focus timer')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            finished
                ? 'Session complete. Well done!'
                : (_running ? 'Stay with it. No distractions.' : 'Pick a length and start.'),
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 240,
              height: 240,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 240,
                    height: 240,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      color: finished ? AppColors.success : scheme.primary,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatClock(_remainingSeconds),
                        style: textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '$_selectedMinutes min session',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final m in const [15, 25, 45, 60])
                ChoiceChip(
                  label: Text('$m min'),
                  selected: _selectedMinutes == m,
                  onSelected: _running ? null : (_) => _setPreset(m),
                ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _topicCtrl,
            enabled: !_running,
            decoration: const InputDecoration(
              labelText: 'What are you working on?',
              prefixIcon: Icon(Icons.flag_outlined),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: finished ? null : _toggleTimer,
                  icon: Icon(_running ? Icons.pause : Icons.play_arrow_rounded),
                  label: Text(_running ? 'Pause' : (_remainingSeconds < totalSec ? 'Resume' : 'Start')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _resetTimer,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _logged ? null : _logCompletedSession,
            icon: Icon(_logged ? Icons.check_circle : Icons.check_circle_outline),
            label: Text(_logged ? 'Saved to your planner' : 'Finish early and save'),
          ),
        ],
      ),
    );
  }
}
