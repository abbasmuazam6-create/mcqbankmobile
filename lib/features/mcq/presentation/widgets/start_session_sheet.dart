import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';

/// Asks the student how many questions and how much time they want, then
/// opens the practice screen (no timer) or the timed test (with a timer).
///
/// Every "start practice / start test" button goes through this so the
/// choice is always offered.
Future<void> startSession(
  BuildContext context, {
  String? nodeId,
  String? title,
  String? difficulty,
  bool mistakes = false,
  int defaultCount = 20,
}) async {
  final choice = await showModalBottomSheet<_SessionChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _StartSessionSheet(
      title: title,
      defaultCount: defaultCount,
      allowTimer: !mistakes,
    ),
  );
  if (choice == null || !context.mounted) return;

  final params = <String, String>{
    'limit': '${choice.count}',
    if (nodeId != null && nodeId.isNotEmpty) 'nodeId': nodeId,
    if (title != null && title.isNotEmpty) 'title': title,
    if (difficulty != null && difficulty.isNotEmpty) 'difficulty': difficulty,
    if (mistakes) 'mode': 'mistakes',
    if (choice.minutes != null) 'minutes': '${choice.minutes}',
  };
  final path =
      choice.minutes != null ? AppRoutes.examSimulator : AppRoutes.mcqPractice;
  context.push(Uri(path: path, queryParameters: params).toString());
}

class _SessionChoice {
  const _SessionChoice(this.count, this.minutes);
  final int count;

  /// Null means practice without a timer.
  final int? minutes;
}

class _StartSessionSheet extends StatefulWidget {
  const _StartSessionSheet({
    required this.title,
    required this.defaultCount,
    required this.allowTimer,
  });

  final String? title;
  final int defaultCount;
  final bool allowTimer;

  @override
  State<_StartSessionSheet> createState() => _StartSessionSheetState();
}

class _StartSessionSheetState extends State<_StartSessionSheet> {
  late int _count = widget.defaultCount;
  bool _timed = false;
  int? _minutes; // null => follow the suggestion

  int get _suggested => ((_count * 3) / 4).ceil().clamp(5, 180);
  int get _effectiveMinutes => _minutes ?? _suggested;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (widget.title?.trim().isNotEmpty ?? false)
                ? widget.title!
                : 'Start a session',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose how long this session should be.',
            style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Text('Questions', style: textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in const [5, 10, 20, 30, 50, 100])
                ChoiceChip(
                  label: Text('$n'),
                  selected: _count == n,
                  onSelected: (_) => setState(() => _count = n),
                ),
            ],
          ),
          if (widget.allowTimer) ...[
            const SizedBox(height: 20),
            Text('Time', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  avatar: const Icon(Icons.all_inclusive, size: 18),
                  label: const Text('No timer'),
                  selected: !_timed,
                  onSelected: (_) => setState(() => _timed = false),
                ),
                for (final m in const [5, 10, 15, 30, 45, 60])
                  ChoiceChip(
                    label: Text('$m min'),
                    selected: _timed && _effectiveMinutes == m,
                    onSelected: (_) => setState(() {
                      _timed = true;
                      _minutes = m;
                    }),
                  ),
              ],
            ),
            if (_timed) ...[
              Slider(
                min: 1,
                max: 180,
                divisions: 179,
                value: _effectiveMinutes.clamp(1, 180).toDouble(),
                label: '$_effectiveMinutes min',
                onChanged: (v) => setState(() => _minutes = v.round()),
              ),
              Text(
                '$_effectiveMinutes minutes for $_count questions',
                style:
                    textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.pop(
                context,
                _SessionChoice(_count, _timed ? _effectiveMinutes : null),
              ),
              icon: Icon(
                _timed ? Icons.timer_outlined : Icons.play_arrow_rounded,
              ),
              label: Text(_timed ? 'Start timed test' : 'Start practice'),
            ),
          ),
        ],
      ),
    );
  }
}
