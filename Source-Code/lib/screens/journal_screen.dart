import 'package:material_ui/material_ui.dart';

import '../data/activity_mood_log.dart';
import '../data/local_profiles.dart';
import '../theme.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => JournalScreenState();
}

class JournalScreenState extends State<JournalScreen> {
  late Future<List<ActivityMoodLog>> _history;

  @override
  void initState() {
    super.initState();
    _history = _load();
  }

  Future<List<ActivityMoodLog>> _load() {
    return ActivityMoodHistory.load(LocalProfiles.current.value.id);
  }

  void refresh() {
    if (!mounted) return;
    setState(() {
      _history = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ActivityMoodLog>>(
      future: _history,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Could not load your journal: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final entries = snapshot.data!;
        if (entries.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 44,
                    color: AppColors.lilac,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Your activity journal',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'After trying a hobby, your before-and-after feelings will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Your journal',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            for (final entry in entries)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.peach,
                    child: Icon(Icons.favorite_rounded, color: AppColors.ink),
                  ),
                  title: Text(entry.activity),
                  subtitle: Text(
                    '${entry.beforeMood ?? 'No before mood'} → ${entry.afterMood ?? 'No after mood'}',
                  ),
                  trailing: Text(
                    '${entry.createdAt.month}/${entry.createdAt.day}',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
