import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart' as db;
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
    final totalSec = (_selectedMinutes * 60).clamp(1, 999999);
    final progress = (_remainingSeconds / totalSec).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Focus Timer')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _topicCtrl,
            enabled: !_running,
            decoration: const InputDecoration(
              labelText: 'Session Goal',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 25, label: Text('25m')),
              ButtonSegment(value: 45, label: Text('45m')),
              ButtonSegment(value: 60, label: Text('60m')),
            ],
            selected: {_selectedMinutes},
            onSelectionChanged: (set) => _setPreset(set.first),
          ),
          const SizedBox(height: 32),
          Center(
            child: SizedBox(
              width: 190,
              height: 190,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                  ),
                  Center(
                    child: Text(
                      _formatClock(_remainingSeconds),
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _toggleTimer,
                  icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                  label: Text(_running ? 'Pause' : 'Start'),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _resetTimer,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _logged ? null : _logCompletedSession,
            icon: const Icon(Icons.check_circle_outline),
            label: Text(_logged ? 'Session Logged' : 'Finish & Log Now'),
          ),
        ],
      ),
    );
  }
}