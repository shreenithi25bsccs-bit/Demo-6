import 'package:material_ui/material_ui.dart';

import '../data/daily_challenge.dart';
import '../data/local_profiles.dart';
import '../theme.dart';
import '../widgets/mood_history_card.dart';
import '../widgets/profile_menu_button.dart';

enum HobbyKind { drawing, mandala, makeup, dreamRoom, garden, cutePet }

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onOpenStudio,
    required this.onOpenQuiz,
    super.key,
  });

  final ValueChanged<HobbyKind> onOpenStudio;
  final VoidCallback onOpenQuiz;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth > 1080
            ? 1080.0
            : constraints.maxWidth;
        final horizontalPadding = constraints.maxWidth < 600 ? 20.0 : 36.0;
        final contentWidth = maxWidth - horizontalPadding * 2;
        final cardWidth = contentWidth;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            28,
            horizontalPadding,
            32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _topBar(),
                  const SizedBox(height: 28),
                  const Text(
                    'HOBBY HUNT',
                    style: TextStyle(
                      color: AppColors.lilac,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Hi there! 👋',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Feeling bored or stuck? Pick a hobby and try something tiny today.',
                    style: TextStyle(color: AppColors.muted, fontSize: 15),
                  ),
                  const SizedBox(height: 20),
                  _welcomeCard(context),
                  const SizedBox(height: 18),
                  _quizCard(),
                  const SizedBox(height: 28),
                  Text(
                    'Pick a hobby',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Friendly activities — take your pick. No pressure, no perfect.',
                    style: TextStyle(color: AppColors.muted, fontSize: 15),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _HobbyCard(
                        width: cardWidth,
                        kind: HobbyKind.drawing,
                        title: 'Drawing',
                        subtitle: 'Make marks, doodles, and little worlds.',
                        color: AppColors.lavender,
                        onTap: () => onOpenStudio(HobbyKind.drawing),
                      ),
                      _HobbyCard(
                        width: cardWidth,
                        kind: HobbyKind.mandala,
                        title: 'Mandala Art',
                        subtitle: 'Slow down with patterns and color.',
                        color: AppColors.mint,
                        onTap: () => onOpenStudio(HobbyKind.mandala),
                      ),
                      _HobbyCard(
                        width: cardWidth,
                        kind: HobbyKind.makeup,
                        title: 'Makeup Artist',
                        subtitle: 'Play with colour, find your glow.',
                        color: AppColors.peach,
                        onTap: () => onOpenStudio(HobbyKind.makeup),
                      ),
                      _HobbyCard(
                        width: cardWidth,
                        kind: HobbyKind.dreamRoom,
                        title: 'Dream Room Designer',
                        subtitle:
                            'Design a cosy little room that feels like you.',
                        color: AppColors.mint,
                        onTap: () => onOpenStudio(HobbyKind.dreamRoom),
                      ),
                      _HobbyCard(
                        width: cardWidth,
                        kind: HobbyKind.garden,
                        title: 'Garden Creator',
                        subtitle: 'Grow a happy little garden full of colour.',
                        color: AppColors.mint,
                        onTap: () => onOpenStudio(HobbyKind.garden),
                      ),
                      _HobbyCard(
                        width: cardWidth,
                        kind: HobbyKind.cutePet,
                        title: 'Cute Pet Creator',
                        subtitle: 'Create an adorable pet and dress it up.',
                        color: AppColors.peach,
                        onTap: () => onOpenStudio(HobbyKind.cutePet),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  const _DailyChallengeCard(),
                  const SizedBox(height: 18),
                  const MoodHistoryCard(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _topBar() {
    return const SizedBox(
      width: double.infinity,
      child: ProfileMenuButton(expanded: true),
    );
  }

  Widget _quizCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpenQuiz,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.peach, AppColors.yellow],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(Icons.quiz_rounded, color: AppColors.lilac, size: 28),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Not sure what to try?',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Take the 30-second vibe quiz and we’ll match you with a hobby.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: AppColors.ink),
            ],
          ),
        ),
      ),
    );
  }

  Widget _welcomeCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.yellow,
        border: Border.all(color: const Color(0xFFE1CFAD)),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white,
                child: const Icon(
                  Icons.school_outlined,
                  color: AppColors.lilac,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Teacher can try',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'A guided try with its own fresh gallery — your art stays safe.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.peach,
                foregroundColor: AppColors.ink,
              ),
              onPressed: () => _tryAsGuest(context),
              icon: const Icon(Icons.school_rounded),
              label: const Text('Let my teacher try'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _tryAsGuest(BuildContext context) async {
    try {
      await LocalProfiles.activateGuest();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You are trying HobbyHunt in your separate Guest profile.',
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the Guest profile: $error')),
      );
    }
  }
}

class HobbiesScreen extends StatelessWidget {
  const HobbiesScreen({required this.onOpenStudio, super.key});

  final ValueChanged<HobbyKind> onOpenStudio;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth < 600 ? 20.0 : 36.0;
        final width = constraints.maxWidth - padding * 2;
        final cardWidth = width;
        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose a hobby',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'A tiny creative challenge is waiting for you.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _HobbyCard(
                    width: cardWidth,
                    kind: HobbyKind.drawing,
                    title: 'Drawing',
                    subtitle: 'Make marks, doodles, and little worlds.',
                    color: AppColors.lavender,
                    onTap: () => onOpenStudio(HobbyKind.drawing),
                  ),
                  _HobbyCard(
                    width: cardWidth,
                    kind: HobbyKind.mandala,
                    title: 'Mandala Art',
                    subtitle: 'Slow down with patterns and color.',
                    color: AppColors.mint,
                    onTap: () => onOpenStudio(HobbyKind.mandala),
                  ),
                  _HobbyCard(
                    width: cardWidth,
                    kind: HobbyKind.makeup,
                    title: 'Makeup Artist',
                    subtitle: 'Play with colour, find your glow.',
                    color: AppColors.peach,
                    onTap: () => onOpenStudio(HobbyKind.makeup),
                  ),
                  _HobbyCard(
                    width: cardWidth,
                    kind: HobbyKind.dreamRoom,
                    title: 'Dream Room Designer',
                    subtitle: 'Design a cosy little room that feels like you.',
                    color: AppColors.mint,
                    onTap: () => onOpenStudio(HobbyKind.dreamRoom),
                  ),
                  _HobbyCard(
                    width: cardWidth,
                    kind: HobbyKind.garden,
                    title: 'Garden Creator',
                    subtitle: 'Grow a happy little garden full of colour.',
                    color: AppColors.mint,
                    onTap: () => onOpenStudio(HobbyKind.garden),
                  ),
                  _HobbyCard(
                    width: cardWidth,
                    kind: HobbyKind.cutePet,
                    title: 'Cute Pet Creator',
                    subtitle: 'Create an adorable pet and dress it up.',
                    color: AppColors.peach,
                    onTap: () => onOpenStudio(HobbyKind.cutePet),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HobbyCard extends StatelessWidget {
  const _HobbyCard({
    required this.width,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final double width;
  final HobbyKind kind;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final emoji = switch (kind) {
      HobbyKind.drawing => '🎨',
      HobbyKind.mandala => '🌸',
      HobbyKind.makeup => '💄',
      HobbyKind.dreamRoom => '🛋️',
      HobbyKind.garden => '🌻',
      HobbyKind.cutePet => '🐶',
    };
    final starterCost = switch (kind) {
      HobbyKind.drawing => '₹115 starter',
      HobbyKind.mandala => '₹75 starter',
      HobbyKind.makeup => '₹170 starter',
      HobbyKind.dreamRoom => '₹90 starter',
      HobbyKind.garden => '₹90 starter',
      HobbyKind.cutePet => '₹90 starter',
    };
    final tags = switch (kind) {
      HobbyKind.drawing => ['Relaxing', 'Easy start', '10–20 min'],
      HobbyKind.mandala => ['Calming', 'Focused', '15–20 min'],
      HobbyKind.makeup => ['Playful', 'Confidence', '5–20 min'],
      HobbyKind.dreamRoom => ['Cosy', 'Creative', '10–15 min'],
      HobbyKind.garden => ['Fresh', 'Calming', '10–15 min'],
      HobbyKind.cutePet => ['Playful', 'Confidence', '5–20 min'],
    };
    return SizedBox(
      width: width,
      child: Material(
        color: color.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Ink(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(color: color.withValues(alpha: 0.85)),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: color.withValues(alpha: 0.75),
                  child: Text(emoji, style: const TextStyle(fontSize: 34)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.muted,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 7,
                        runSpacing: 5,
                        children: [
                          for (final tag in tags)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          const _HobbyMeta(
                            icon: Icons.calendar_month_rounded,
                            label: '7-day challenge',
                          ),
                          _HobbyMeta(
                            icon: Icons.savings_rounded,
                            label: starterCost,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.ink,
                  size: 26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HobbyMeta extends StatelessWidget {
  const _HobbyMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.ink),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

class _DailyChallengeCard extends StatelessWidget {
  const _DailyChallengeCard();

  @override
  Widget build(BuildContext context) {
    final challenge = DailyCreativeChallenge.forDate(DateTime.now());
    final mandalaName =
        DailyCreativeChallenge.mandalaNames[challenge.mandalaIndex];
    final makeupTheme = challenge.makeupTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.yellow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: AppColors.ink),
              SizedBox(width: 10),
              Text(
                "Today's tiny creative challenges",
                style: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ChallengeLine(
            label: 'Mandala · $mandalaName',
            prompt: challenge.mandalaPrompt,
          ),
          const SizedBox(height: 9),
          _ChallengeLine(
            label: 'Makeup · ${makeupTheme.name}',
            prompt: makeupTheme.prompt,
          ),
        ],
      ),
    );
  }
}

class _ChallengeLine extends StatelessWidget {
  const _ChallengeLine({required this.label, required this.prompt});

  final String label;
  final String prompt;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 5),
          child: Icon(Icons.circle, color: AppColors.lilac, size: 7),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: const TextStyle(color: AppColors.ink, height: 1.4),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: prompt),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
