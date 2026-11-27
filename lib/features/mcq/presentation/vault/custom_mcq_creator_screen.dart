import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';

class CustomMcqCreatorScreen extends ConsumerStatefulWidget {
  const CustomMcqCreatorScreen({super.key});

  @override
  ConsumerState<CustomMcqCreatorScreen> createState() => _CustomMcqCreatorScreenState();
}

class _CustomMcqCreatorScreenState extends ConsumerState<CustomMcqCreatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _deckCtrl = TextEditingController(text: 'My Revision Deck');
  final _subjectCtrl = TextEditingController();
  final _promptCtrl = TextEditingController();
  final _trickCtrl = TextEditingController();
  final List<TextEditingController> _optionCtrls =
  List.generate(4, (_) => TextEditingController());
  int _correctIndex = 0;
  bool _saving = false;

  @override
  void dispose() {
    _deckCtrl.dispose();
    _subjectCtrl.dispose();
    _promptCtrl.dispose();
    _trickCtrl.dispose();
    for (final c in _optionCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _saveCustomMcq() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final database = ref.read(appDatabaseProvider);
    final syncQueue = ref.read(syncQueueProvider);
    final id = 'cmcq_${DateTime.now().microsecondsSinceEpoch}';
    final now = DateTime.now().toUtc();
    final options = _optionCtrls.map((c) => c.text.trim()).toList();

    await database.transaction(() async {
      await database.into(database.customMcqs).insert(
        db.CustomMcqsCompanion.insert(
          id: id,
          deckName: _deckCtrl.text.trim(),
          subject: _subjectCtrl.text.trim(),
          prompt: _promptCtrl.text.trim(),
          optionsJson: jsonEncode(options),
          correctIndex: _correctIndex,
          memoryTrick: Value(
            _trickCtrl.text.trim().isEmpty ? null : _trickCtrl.text.trim(),
          ),
          updatedAt: now,
        ),
      );

      await syncQueue.enqueue(
        entityType: 'custom_mcq',
        entityId: id,
        operation: 'upsert',
        payloadJson: jsonEncode({
          'id': id,
          'deck_name': _deckCtrl.text.trim(),
          'subject': _subjectCtrl.text.trim(),
          'prompt': _promptCtrl.text.trim(),
          'options': options,
          'correct_index': _correctIndex,
          'memory_trick': _trickCtrl.text.trim(),
          'updated_at': now.toIso8601String(),
        }),
      );
    });

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Custom MCQ')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _deckCtrl,
              decoration: const InputDecoration(
                labelText: 'Deck Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _subjectCtrl,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _promptCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Question Prompt',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Text('Options (select the correct answer)',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            RadioGroup<int>(
              groupValue: _correctIndex,
              onChanged: (val) {
                if (val != null) setState(() => _correctIndex = val);
              },
              child: Column(
                children: List.generate(4, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Radio<int>(value: i),
                        Expanded(
                          child: TextFormField(
                            controller: _optionCtrls[i],
                            decoration: InputDecoration(
                              labelText: 'Option ${String.fromCharCode(65 + i)}',
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _trickCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Memory Trick / Mnemonic (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _saveCustomMcq,
              child: Text(_saving ? 'Saving...' : 'Save to Offline Vault'),
            ),
          ],
        ),
      ),
    );
  }
}