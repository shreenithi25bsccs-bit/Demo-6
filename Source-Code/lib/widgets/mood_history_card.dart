import 'package:material_ui/material_ui.dart';

import '../data/activity_mood_log.dart';
import '../data/local_profiles.dart';
import '../theme.dart';

class MoodHistoryCard extends StatefulWidget {
  const MoodHistoryCard({super.key});

  @override
  State<MoodHistoryCard> createState() => _MoodHistoryCardState();
}

class _MoodHistoryCardState extends State<MoodHistoryCard> {
  late Future<List<ActivityMoodLog>> _history;

  @override
  void initState() {
    super.initState();
    _load();
    LocalProfiles.current.addListener(_load);
    ActivityMoodHistory.revision.addListener(_load);
  }

  @override
  void dispose() {
    LocalProfiles.current.removeListener(_load);
    ActivityMoodHistory.revision.removeListener(_load);
    super.dispose();
  }

  void _load() {
    _history = ActivityMoodHistory.load(LocalProfiles.current.value.id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.favorite_border_rounded, color: AppColors.lilac),
                SizedBox(width: 9),
                Text(
                  'Your recent check-ins',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<ActivityMoodLog>>(
              future: _history,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Mood history could not be loaded: ${snapshot.error}',
                    style: const TextStyle(color: AppColors.muted),
                  );
                }
                if (!snapshot.hasData) {
                  return const LinearProgressIndicator();
                }
                final entries = snapshot.data!.take(3).toList();
                if (entries.isEmpty) {
                  return const Text(
                    'Your before-and-after check-ins will appear here.',
                    style: TextStyle(color: AppColors.muted),
                  );
                }
                return Column(children: entries.map(_entryRow).toList());
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _entryRow(ActivityMoodLog entry) {
    final before = entry.beforeMood ?? 'Skipped';
    final after = entry.afterMood ?? 'Skipped';
    final summary = entry.beforeMood == null && entry.afterMood == null
        ? 'Moods skipped'
        : '$before  →  $after';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              entry.activity,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            summary,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
