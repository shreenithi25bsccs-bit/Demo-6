import 'package:material_ui/material_ui.dart';

class MoodCheckInDialog extends StatefulWidget {
  const MoodCheckInDialog({
    required this.activity,
    required this.isAfter,
    super.key,
  });

  final String activity;
  final bool isAfter;

  static Future<String?> show(
    BuildContext context, {
    required String activity,
    required bool isAfter,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => MoodCheckInDialog(activity: activity, isAfter: isAfter),
    );
  }

  @override
  State<MoodCheckInDialog> createState() => _MoodCheckInDialogState();
}

class _MoodCheckInDialogState extends State<MoodCheckInDialog> {
  static const _moods = ['Happy', 'Calm', 'Normal', 'Bored', 'Tired'];

  String? _selectedMood;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isAfter
            ? 'After ${widget.activity.toLowerCase()}'
            : 'Before ${widget.activity.toLowerCase()}',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('How are you feeling right now?'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: _moods.map((mood) {
              return ChoiceChip(
                selected: _selectedMood == mood,
                label: Text(mood),
                onSelected: (_) => setState(() => _selectedMood = mood),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          const Text(
            'A quick check-in for you, not a test.',
            style: TextStyle(color: Color(0xFF777483), fontSize: 12),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Skip'),
        ),
        FilledButton(
          onPressed: _selectedMood == null
              ? null
              : () => Navigator.of(context).pop(_selectedMood),
          child: Text(widget.isAfter ? 'Done' : 'Start activity'),
        ),
      ],
    );
  }
}
