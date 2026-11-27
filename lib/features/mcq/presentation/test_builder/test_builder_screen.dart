import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../hub/study_hub_screen.dart';

class TestBuilderScreen extends ConsumerStatefulWidget {
  const TestBuilderScreen({super.key});

  @override
  ConsumerState<TestBuilderScreen> createState() => _TestBuilderScreenState();
}

class _TestBuilderScreenState extends ConsumerState<TestBuilderScreen> {
  String? _selectedNodeId;
  String _difficulty = 'all';
  bool _unattemptedOnly = false;
  int _questionCount = 20;
  bool _timedExamMode = false;

  void _startCustomTest() {
    final params = <String, String>{
      'limit': '$_questionCount',
      if (_selectedNodeId != null) 'nodeId': _selectedNodeId!,
      if (_difficulty != 'all') 'difficulty': _difficulty,
      if (_unattemptedOnly) 'unattempted': 'true',
    };

    final targetPath = _timedExamMode ? AppRoutes.examSimulator : AppRoutes.mcqPractice;
    final uri = Uri(path: targetPath, queryParameters: params);
    context.push(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final nodesAsync = ref.watch(curriculumNodesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Custom Test Builder')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Subject / Chapter', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          nodesAsync.when(
            data: (nodes) => DropdownButtonFormField<String?>(
              initialValue: _selectedNodeId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'All Subjects & Chapters',
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All Subjects & Chapters'),
                ),
                ...nodes.map(
                      (n) => DropdownMenuItem<String?>(
                    value: n.id,
                    child: Text(n.title.isEmpty ? n.id : '${n.title} (${n.level})'),
                  ),
                ),
              ],
              onChanged: (val) => setState(() => _selectedNodeId = val),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const Text('Could not load nodes'),
          ),
          const SizedBox(height: 20),
          Text('Difficulty', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'all', label: Text('All')),
              ButtonSegment(value: 'easy', label: Text('Easy')),
              ButtonSegment(value: 'medium', label: Text('Medium')),
              ButtonSegment(value: 'hard', label: Text('Hard')),
            ],
            selected: {_difficulty},
            onSelectionChanged: (set) => setState(() => _difficulty = set.first),
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Unattempted questions only'),
            subtitle: const Text('Skip questions you have already solved'),
            value: _unattemptedOnly,
            onChanged: (val) => setState(() => _unattemptedOnly = val),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Timed Exam Simulator mode'),
            subtitle: const Text('Hides explanations until test submission'),
            value: _timedExamMode,
            onChanged: (val) => setState(() => _timedExamMode = val),
          ),
          const SizedBox(height: 12),
          Text('Number of Questions: $_questionCount'),
          Slider(
            min: 5,
            max: 100,
            divisions: 19,
            value: _questionCount.toDouble(),
            label: '$_questionCount',
            onChanged: (val) => setState(() => _questionCount = val.round()),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _startCustomTest,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Custom Test'),
          ),
        ],
      ),
    );
  }
}