import 'package:material_ui/material_ui.dart';

import '../data/activity_mood_log.dart';
import '../data/activity_quiz_history.dart';
import '../data/local_profiles.dart';
import '../data/saved_artwork.dart';
import '../theme.dart';
import '../widgets/profile_menu_button.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => ProgressScreenState();
}

class ProgressScreenState extends State<ProgressScreen> {
  late Future<_ProgressSnapshot> _snapshot;

  @override
  void initState() {
    super.initState();
    _snapshot = _loadSnapshot();
    LocalProfiles.current.addListener(refresh);
    ArtworkGallery.revision.addListener(refresh);
    ActivityMoodHistory.revision.addListener(refresh);
    ActivityQuizHistory.revision.addListener(refresh);
  }

  @override
  void dispose() {
    LocalProfiles.current.removeListener(refresh);
    ArtworkGallery.revision.removeListener(refresh);
    ActivityMoodHistory.revision.removeListener(refresh);
    ActivityQuizHistory.revision.removeListener(refresh);
    super.dispose();
  }

  void refresh() {
    if (!mounted) return;
    setState(() {
      _snapshot = _loadSnapshot();
    });
  }

  Future<_ProgressSnapshot> _loadSnapshot() async {
    final profileId = LocalProfiles.current.value.id;
    final artworks = await ArtworkGallery.load(profileId: profileId);
    final activities = await ActivityMoodHistory.load(profileId);
    final quizzes = await ActivityQuizHistory.load(profileId);
    return _ProgressSnapshot(
      artworks: artworks,
      activities: activities,
      quizzes: quizzes,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Progress',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'See your saved artworks and quiz results for each hobby.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const ProfileMenuButton(),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<_ProgressSnapshot>(
            future: _snapshot,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Your progress could not be loaded.',
                          style: TextStyle(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        TextButton(
                          onPressed: refresh,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1000
                      ? 3
                      : constraints.maxWidth >= 620
                      ? 2
                      : 1;
                  final cardWidth =
                      (constraints.maxWidth - 48 - (columns - 1) * 14) /
                      columns;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        SizedBox(
                          width: constraints.maxWidth - 48,
                          child: _JourneyOverview(
                            artworkCount: snapshot.data!.artworks.length,
                            quizCount:
                                snapshot.data!.quizzes.length +
                                snapshot.data!.artworks
                                    .where(
                                      (artwork) =>
                                          artwork.feedbackSummary != null,
                                    )
                                    .length,
                          ),
                        ),
                        ..._hobbies.map((hobby) {
                          final activities =
                              snapshot.data!.activities
                                  .where(
                                    (entry) => entry.activity == hobby.activity,
                                  )
                                  .toList()
                                ..sort(
                                  (first, second) => second.createdAt.compareTo(
                                    first.createdAt,
                                  ),
                                );
                          final artworks =
                              snapshot.data!.artworks
                                  .where(hobby.matchesArtwork)
                                  .toList()
                                ..sort(
                                  (first, second) => second.createdAt.compareTo(
                                    first.createdAt,
                                  ),
                                );
                          String? latestQuizSummary;
                          DateTime? latestQuizDate;
                          for (final artwork in artworks) {
                            if (artwork.feedbackSummary != null &&
                                (latestQuizDate == null ||
                                    artwork.createdAt.isAfter(
                                      latestQuizDate,
                                    ))) {
                              latestQuizSummary = artwork.feedbackSummary;
                              latestQuizDate = artwork.createdAt;
                            }
                          }
                          for (final quiz in snapshot.data!.quizzes) {
                            if (quiz.activity == hobby.activity &&
                                (latestQuizDate == null ||
                                    quiz.createdAt.isAfter(latestQuizDate))) {
                              latestQuizSummary = quiz.summary;
                              latestQuizDate = quiz.createdAt;
                            }
                          }

                          return SizedBox(
                            width: cardWidth,
                            child: _HobbyProgressCard(
                              hobby: hobby,
                              completedCount: activities.length,
                              savedCount: artworks.length,
                              latestActivity: activities.isEmpty
                                  ? null
                                  : activities.first,
                              latestQuizSummary: latestQuizSummary,
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _JourneyOverview extends StatelessWidget {
  const _JourneyOverview({required this.artworkCount, required this.quizCount});

  final int artworkCount;
  final int quizCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.peach, AppColors.yellow],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR JOURNEY SO FAR',
            style: TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _JourneyCount(
                  emoji: '🎨',
                  count: artworkCount,
                  label: 'Artworks',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _JourneyCount(
                  emoji: '📝',
                  count: quizCount,
                  label: 'Quiz results',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JourneyCount extends StatelessWidget {
  const _JourneyCount({
    required this.emoji,
    required this.count,
    required this.label,
  });

  final String emoji;
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          Text(
            '$count',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          Text(label, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _ProgressSnapshot {
  const _ProgressSnapshot({
    required this.artworks,
    required this.activities,
    required this.quizzes,
  });

  final List<SavedArtwork> artworks;
  final List<ActivityMoodLog> activities;
  final List<ActivityQuizResult> quizzes;
}

class _HobbySummary {
  const _HobbySummary({
    required this.activity,
    required this.title,
    required this.icon,
    required this.color,
  });

  final String activity;
  final String title;
  final IconData icon;
  final Color color;

  bool matchesArtwork(SavedArtwork artwork) {
    return switch (activity) {
      'Drawing' => artwork.title.startsWith('Drawing '),
      'Mandala Art' => artwork.title.startsWith('Mandala '),
      'Makeup Artist' => artwork.title.startsWith('Makeup look '),
      'Dream Room Designer' => artwork.title.startsWith('Dream Room '),
      'Garden Creator' => artwork.title.startsWith('Garden '),
      'Cute Pet Creator' => artwork.title.startsWith('Cute Pet '),
      _ => false,
    };
  }
}

const _hobbies = [
  _HobbySummary(
    activity: 'Drawing',
    title: 'Drawing',
    icon: Icons.draw_rounded,
    color: AppColors.lavender,
  ),
  _HobbySummary(
    activity: 'Mandala Art',
    title: 'Mandala Art',
    icon: Icons.local_florist_rounded,
    color: AppColors.mint,
  ),
  _HobbySummary(
    activity: 'Makeup Artist',
    title: 'Makeup Artist',
    icon: Icons.face_retouching_natural_rounded,
    color: AppColors.peach,
  ),
  _HobbySummary(
    activity: 'Dream Room Designer',
    title: 'Dream Room Designer',
    icon: Icons.weekend_rounded,
    color: AppColors.mint,
  ),
  _HobbySummary(
    activity: 'Garden Creator',
    title: 'Garden Creator',
    icon: Icons.yard_rounded,
    color: AppColors.mint,
  ),
  _HobbySummary(
    activity: 'Cute Pet Creator',
    title: 'Cute Pet Creator',
    icon: Icons.pets_rounded,
    color: AppColors.peach,
  ),
];

class _HobbyProgressCard extends StatelessWidget {
  const _HobbyProgressCard({
    required this.hobby,
    required this.completedCount,
    required this.savedCount,
    required this.latestActivity,
    required this.latestQuizSummary,
  });

  final _HobbySummary hobby;
  final int completedCount;
  final int savedCount;
  final ActivityMoodLog? latestActivity;
  final String? latestQuizSummary;

  @override
  Widget build(BuildContext context) {
    final moodSummary = latestActivity == null
        ? 'No activity check-in yet.'
        : latestActivity!.beforeMood == null &&
              latestActivity!.afterMood == null
        ? 'Moods skipped'
        : '${latestActivity!.beforeMood ?? 'Skipped'} → ${latestActivity!.afterMood ?? 'Skipped'}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: hobby.color,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(hobby.icon, color: AppColors.ink),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    hobby.title,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _CountLabel(
                    label: 'Activities',
                    value: completedCount,
                  ),
                ),
                Expanded(
                  child: _CountLabel(label: 'Saved art', value: savedCount),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SummaryLine(label: 'Latest mood', value: moodSummary),
            const SizedBox(height: 10),
            _SummaryLine(
              label: 'Latest quiz',
              value:
                  latestQuizSummary ??
                  (savedCount == 0
                      ? 'Save an artwork and try its optional quiz.'
                      : 'No quiz completed yet.'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountLabel extends StatelessWidget {
  const _CountLabel({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: AppColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
