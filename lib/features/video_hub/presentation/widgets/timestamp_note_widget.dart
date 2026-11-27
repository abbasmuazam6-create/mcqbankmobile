import 'package:flutter/material.dart';

class TimestampNote {
  const TimestampNote({required this.seconds, required this.text});

  final int seconds;
  final String text;

  Map<String, dynamic> toJson() => {'seconds': seconds, 'text': text};

  factory TimestampNote.fromJson(Map<String, dynamic> json) => TimestampNote(
    seconds: (json['seconds'] as num?)?.toInt() ?? 0,
    text: (json['text'] ?? '').toString(),
  );
}

class TimestampNoteWidget extends StatelessWidget {
  const TimestampNoteWidget({
    super.key,
    required this.notes,
    required this.onSeekToSeconds,
    required this.onAddNote,
  });

  final List<TimestampNote> notes;
  final ValueChanged<int> onSeekToSeconds;
  final VoidCallback onAddNote;

  String _formatStamp(int totalSec) {
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Timestamped Notes', style: Theme.of(context).textTheme.titleMedium),
            TextButton.icon(
              onPressed: onAddNote,
              icon: const Icon(Icons.add_comment_outlined, size: 18),
              label: const Text('Pin Note'),
            ),
          ],
        ),
        if (notes.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No notes pinned yet. Tap "Pin Note" at any moment.'),
          )
        else
          ...notes.map(
                (note) => Card(
              child: ListTile(
                leading: ActionChip(
                  label: Text(_formatStamp(note.seconds)),
                  onPressed: () => onSeekToSeconds(note.seconds),
                ),
                title: Text(note.text),
              ),
            ),
          ),
      ],
    );
  }
}