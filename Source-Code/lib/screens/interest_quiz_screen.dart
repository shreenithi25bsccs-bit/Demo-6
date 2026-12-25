import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'home_screen.dart';

class InterestQuizScreen extends StatefulWidget {
  const InterestQuizScreen({required this.onOpenStudio, super.key});

  final ValueChanged<HobbyKind> onOpenStudio;

  @override
  State<InterestQuizScreen> createState() => _InterestQuizScreenState();
}

class _InterestQuizScreenState extends State<InterestQuizScreen> {
  static const _questions = [
    (
      'What sounds good right now?',
      [
        ('A quiet, calming moment', HobbyKind.mandala),
        ('Making something my own', HobbyKind.drawing),
        ('Trying a playful new look', HobbyKind.makeup),
        ('Designing a cosy space', HobbyKind.dreamRoom),
        ('Growing a little garden', HobbyKind.garden),
        ('Creating a cute pet', HobbyKind.cutePet),
      ],
    ),
    (
      'Pick the activity that feels easiest to start.',
      [
        ('Coloring a pattern', HobbyKind.mandala),
        ('Doodling whatever comes to mind', HobbyKind.drawing),
        ('Choosing fun colors and shades', HobbyKind.makeup),
        ('Picking room colours and decor', HobbyKind.dreamRoom),
        ('Choosing flowers and plants', HobbyKind.garden),
        ('Picking a pet and accessories', HobbyKind.cutePet),
      ],
    ),
    (
      'How would you like to feel after?',
      [
        ('Relaxed and settled', HobbyKind.mandala),
        ('Proud of something I made', HobbyKind.drawing),
        ('Creative and a little bold', HobbyKind.makeup),
        ('Cosy and inspired', HobbyKind.dreamRoom),
        ('Fresh and connected to nature', HobbyKind.garden),
        ('Playful and cheerful', HobbyKind.cutePet),
      ],
    ),
  ];

  final List<HobbyKind> _answers = [];
  HobbyKind? _result;

  void _choose(HobbyKind kind) {
    setState(() {
      _answers.add(kind);
      if (_answers.length == _questions.length) {
        final counts = <HobbyKind, int>{};
        for (final answer in _answers) {
          counts.update(answer, (count) => count + 1, ifAbsent: () => 1);
        }
        _result = HobbyKind.values.firstWhere(
          (hobby) =>
              counts[hobby] == counts.values.reduce((a, b) => a > b ? a : b),
        );
      }
    });
  }

  void _restart() {
    setState(() {
      _answers.clear();
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.sizeOf(context).width < 600 ? 20.0 : 36.0;
    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: _result == null ? _buildQuestion(context) : _buildResult(),
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final questionIndex = _answers.length;
    final question = _questions[questionIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Find your hobby match',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'Question ${questionIndex + 1} of ${_questions.length} · no wrong answers',
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 24),
        Text(
          question.$1,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        for (final option in question.$2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(18),
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () => _choose(option.$2),
                child: Text(option.$1),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResult() {
    final hobby = _result!;
    final title = switch (hobby) {
      HobbyKind.drawing => 'Drawing',
      HobbyKind.mandala => 'Mandala Art',
      HobbyKind.makeup => 'Makeup Artist',
      HobbyKind.dreamRoom => 'Dream Room Designer',
      HobbyKind.garden => 'Garden Creator',
      HobbyKind.cutePet => 'Cute Pet Creator',
    };
    final description = switch (hobby) {
      HobbyKind.drawing => 'Try a relaxed doodle and see where it takes you.',
      HobbyKind.mandala => 'Color a pattern, one little space at a time.',
      HobbyKind.makeup => 'Play with colors and create a look just for fun.',
      HobbyKind.dreamRoom => 'Design a cosy room with colors and decorations.',
      HobbyKind.garden => 'Create a cheerful garden full of plants and color.',
      HobbyKind.cutePet => 'Create a cute pet and pick a playful accessory.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.auto_awesome_rounded,
          color: AppColors.lilac,
          size: 36,
        ),
        const SizedBox(height: 12),
        const Text(
          'Your hobby match',
          style: TextStyle(color: AppColors.muted, fontSize: 15),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(description, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => widget.onOpenStudio(hobby),
          icon: const Icon(Icons.arrow_forward_rounded),
          label: const Text('Try this hobby'),
        ),
        TextButton(
          onPressed: _restart,
          child: const Text('Take the quiz again'),
        ),
      ],
    );
  }
}
