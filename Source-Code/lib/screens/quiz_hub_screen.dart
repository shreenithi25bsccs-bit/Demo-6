import 'package:material_ui/material_ui.dart';

import '../data/activity_quiz_history.dart';
import '../data/local_profiles.dart';
import '../theme.dart';
import 'home_screen.dart';

class QuizHubScreen extends StatefulWidget {
  const QuizHubScreen({required this.onOpenStudio, super.key});

  final ValueChanged<HobbyKind> onOpenStudio;

  @override
  State<QuizHubScreen> createState() => _QuizHubScreenState();
}

class _QuizHubScreenState extends State<QuizHubScreen> {
  HobbyKind? _activeHobby;
  bool _isVibeQuiz = false;
  bool _saved = false;
  bool _saving = false;
  final List<String> _answers = [];
  final Map<HobbyKind, int> _scores = {};

  static const _hobbies = [
    _QuizHobby(
      HobbyKind.dreamRoom,
      'Dream Room Designer',
      'Favourite design, colour, decorations and your experience.',
      '🛋️',
      AppColors.mint,
    ),
    _QuizHobby(
      HobbyKind.garden,
      'Garden Creator',
      'Favourite colours, decorations, plants and your experience.',
      '🌻',
      AppColors.mint,
    ),
    _QuizHobby(
      HobbyKind.cutePet,
      'Cute Pet Creator',
      'Favourite pet, colour, decorations and your experience.',
      '🐶',
      AppColors.peach,
    ),
    _QuizHobby(
      HobbyKind.drawing,
      'Drawing',
      'How did drawing feel? Did you enjoy it?',
      '🎨',
      AppColors.peach,
    ),
    _QuizHobby(
      HobbyKind.mandala,
      'Mandala Art',
      'Colours, relaxation and how much you enjoyed it.',
      '🌸',
      AppColors.lavender,
    ),
    _QuizHobby(
      HobbyKind.makeup,
      'Makeup Artist',
      'Did you enjoy the look? Was it easy?',
      '💄',
      AppColors.peach,
    ),
  ];

  bool get _inQuiz => _isVibeQuiz || _activeHobby != null;

  List<_QuizQuestion> get _questions =>
      _isVibeQuiz ? _vibeQuestions : _questionsFor(_activeHobby!);

  void _startVibeQuiz() {
    setState(() {
      _isVibeQuiz = true;
      _resetAnswers();
    });
  }

  void _startHobbyQuiz(HobbyKind hobby) {
    setState(() {
      _activeHobby = hobby;
      _resetAnswers();
    });
  }

  void _resetAnswers() {
    _answers.clear();
    _scores.clear();
    _saved = false;
    _saving = false;
  }

  void _backToHub() {
    setState(() {
      _activeHobby = null;
      _isVibeQuiz = false;
      _resetAnswers();
    });
  }

  Future<void> _choose(_QuizOption option) async {
    if (_saving || _saved) return;
    setState(() {
      _answers.add(option.label);
      if (_isVibeQuiz) {
        _scores.update(option.hobby, (score) => score + 1, ifAbsent: () => 1);
      }
    });
    if (_answers.length < _questions.length) return;

    setState(() => _saving = true);
    final activity = _isVibeQuiz ? 'Vibe Quiz' : _titleFor(_activeHobby!);
    try {
      await ActivityQuizHistory.add(
        profileId: LocalProfiles.current.value.id,
        activity: activity,
        answers: List.unmodifiable(_answers),
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _answers.removeLast();
        _saving = false;
        if (_isVibeQuiz) {
          _scores.update(option.hobby, (score) => score - 1, ifAbsent: () => 0);
          if (_scores[option.hobby] == 0) _scores.remove(option.hobby);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save quiz result: $error')),
      );
    }
  }

  HobbyKind get _recommendation {
    if (!_isVibeQuiz) return _activeHobby!;
    return HobbyKind.values.reduce(
      (best, candidate) =>
          (_scores[candidate] ?? 0) > (_scores[best] ?? 0) ? candidate : best,
    );
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.sizeOf(context).width < 600 ? 20.0 : 36.0;
    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: !_inQuiz
              ? _buildHub(context)
              : _saved
              ? _buildResult(context)
              : _saving
              ? const Padding(
                  padding: EdgeInsets.all(60),
                  child: Center(child: CircularProgressIndicator()),
                )
              : _buildQuestion(context),
        ),
      ),
    );
  }

  Widget _buildHub(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quiz',
          style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(
          'Pick a quiz',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Each hobby quiz has six questions about your activity. Take the six-question Vibe Quiz if you are not sure what to try.',
          style: TextStyle(color: AppColors.muted),
        ),
        const Text(
          'NEW CREATOR QUIZZES',
          style: TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 10),
        for (final hobby in _hobbies.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _QuizCard(
              title: '${hobby.title} Quiz',
              subtitle: hobby.subtitle,
              emoji: hobby.emoji,
              color: hobby.color,
              onTap: () => _startHobbyQuiz(hobby.kind),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'DRAWING, MANDALA ART & MAKEUP ARTIST',
          style: TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 10),
        for (final hobby in _hobbies.skip(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _QuizCard(
              title: '${hobby.title} Quiz',
              subtitle: hobby.subtitle,
              emoji: hobby.emoji,
              color: hobby.color,
              onTap: () => _startHobbyQuiz(hobby.kind),
            ),
          ),
        const SizedBox(height: 12),
        _QuizCard(
          title: 'Vibe Quiz',
          subtitle:
              'Not sure what to try? Six quick questions will suggest a hobby.',
          emoji: '🎯',
          color: AppColors.yellow,
          onTap: _startVibeQuiz,
        ),
      ],
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final index = _answers.length;
    final question = _questions[index];
    final hobby = _isVibeQuiz
        ? null
        : _hobbies.firstWhere((item) => item.kind == _activeHobby);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _backToHub,
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('All quizzes'),
        ),
        const SizedBox(height: 12),
        Text(
          _isVibeQuiz ? 'Vibe Quiz' : '${hobby!.title} Quiz',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'Question ${index + 1} of ${_questions.length} · no wrong answers',
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 24),
        Text(
          question.prompt,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        for (final option in question.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(17),
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () => _choose(option),
                child: Text(option.label),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResult(BuildContext context) {
    final hobby = _recommendation;
    final hobbyInfo = _hobbies.firstWhere((entry) => entry.kind == hobby);
    final title = _isVibeQuiz ? 'Your hobby match' : 'Your quiz is complete!';
    final description = _isVibeQuiz
        ? 'Your answers point to ${hobbyInfo.title}. ${hobbyInfo.subtitle}'
        : 'Your ${hobbyInfo.title.toLowerCase()} answers are saved to Progress.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _backToHub,
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('All quizzes'),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        _QuizCard(
          title: hobbyInfo.title,
          subtitle: description,
          emoji: hobbyInfo.emoji,
          color: hobbyInfo.color,
          onTap: () {},
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => widget.onOpenStudio(hobby),
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text('Try ${hobbyInfo.title}'),
        ),
        TextButton(
          onPressed: _backToHub,
          child: const Text('Choose another quiz'),
        ),
      ],
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.48),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white.withValues(alpha: 0.7),
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizHobby {
  const _QuizHobby(
    this.kind,
    this.title,
    this.subtitle,
    this.emoji,
    this.color,
  );

  final HobbyKind kind;
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
}

class _QuizOption {
  const _QuizOption(this.label, this.hobby);
  final String label;
  final HobbyKind hobby;
}

class _QuizQuestion {
  const _QuizQuestion(this.prompt, this.options);
  final String prompt;
  final List<_QuizOption> options;
}

const _vibeQuestions = [
  _QuizQuestion('What sounds good right now?', [
    _QuizOption('A quiet, calming moment', HobbyKind.mandala),
    _QuizOption('Making something my own', HobbyKind.drawing),
    _QuizOption('Trying a playful new look', HobbyKind.makeup),
    _QuizOption('Designing a cosy space', HobbyKind.dreamRoom),
    _QuizOption('Growing a little garden', HobbyKind.garden),
    _QuizOption('Creating a cute pet', HobbyKind.cutePet),
  ]),
  _QuizQuestion('Pick an easy first step.', [
    _QuizOption('Colour a pattern', HobbyKind.mandala),
    _QuizOption('Doodle what comes to mind', HobbyKind.drawing),
    _QuizOption('Choose fun makeup shades', HobbyKind.makeup),
    _QuizOption('Pick room colours and decor', HobbyKind.dreamRoom),
    _QuizOption('Choose flowers and plants', HobbyKind.garden),
    _QuizOption('Pick a pet and an accessory', HobbyKind.cutePet),
  ]),
  _QuizQuestion('How would you like to feel after?', [
    _QuizOption('Relaxed and settled', HobbyKind.mandala),
    _QuizOption('Proud of something I made', HobbyKind.drawing),
    _QuizOption('Creative and bold', HobbyKind.makeup),
    _QuizOption('Cosy and inspired', HobbyKind.dreamRoom),
    _QuizOption('Fresh and connected to nature', HobbyKind.garden),
    _QuizOption('Playful and cheerful', HobbyKind.cutePet),
  ]),
  _QuizQuestion('Choose a creative setting.', [
    _QuizOption('A sketchbook and pencil', HobbyKind.drawing),
    _QuizOption('A quiet spot to colour', HobbyKind.mandala),
    _QuizOption('A mirror and colourful makeup', HobbyKind.makeup),
    _QuizOption('A room full of decor ideas', HobbyKind.dreamRoom),
    _QuizOption('A sunny place with plants', HobbyKind.garden),
    _QuizOption('A playful pet world', HobbyKind.cutePet),
  ]),
  _QuizQuestion('Which little project sounds best?', [
    _QuizOption('Draw a favourite object', HobbyKind.drawing),
    _QuizOption('Fill a page with patterns', HobbyKind.mandala),
    _QuizOption('Create a new makeup look', HobbyKind.makeup),
    _QuizOption('Plan a cosy corner', HobbyKind.dreamRoom),
    _QuizOption('Arrange a mini flower bed', HobbyKind.garden),
    _QuizOption('Design a pet character', HobbyKind.cutePet),
  ]),
  _QuizQuestion('What would you most enjoy choosing?', [
    _QuizOption('Shapes and lines', HobbyKind.drawing),
    _QuizOption('Repeating patterns', HobbyKind.mandala),
    _QuizOption('Shades and textures', HobbyKind.makeup),
    _QuizOption('Furniture and colours', HobbyKind.dreamRoom),
    _QuizOption('Flowers and leaves', HobbyKind.garden),
    _QuizOption('A pet and its accessories', HobbyKind.cutePet),
  ]),
];

List<_QuizQuestion> _questionsFor(HobbyKind hobby) {
  final questions = switch (hobby) {
    HobbyKind.drawing => (
      'Drawing',
      [
        (
          'What did you enjoy drawing most?',
          ['Flowers', 'Everyday things', 'Imaginary characters'],
        ),
        (
          'Which drawing tool felt best?',
          ['Pencil', 'Colour pencils', 'A thick brush'],
        ),
        (
          'Which part of drawing did you enjoy most?',
          ['Quick doodles', 'Little details', 'A tiny scene'],
        ),
        ('How did you feel while drawing?', ['Relaxed', 'Focused', 'Creative']),
        (
          'What felt easiest to draw?',
          ['Simple shapes', 'Adding colours', 'Small details'],
        ),
        (
          'What would you like to try next?',
          [
            'A new drawing technique',
            'A colourful picture',
            'A scene from imagination',
          ],
        ),
      ],
    ),
    HobbyKind.mandala => (
      'Mandala Art',
      [
        (
          'Which colours did you enjoy using?',
          ['Warm colours', 'Cool colours', 'A little of everything'],
        ),
        (
          'Which pattern did you enjoy making?',
          ['Slow and simple', 'Small repeated details', 'Bright and busy'],
        ),
        (
          'How did making your mandala make you feel?',
          ['Calm', 'Focused', 'Playful'],
        ),
        (
          'Which part felt most relaxing?',
          [
            'Choosing the colours',
            'Repeating the patterns',
            'Adding final details',
          ],
        ),
        (
          'Which tool did you enjoy using?',
          [
            'Pencil and paper',
            'Fine pens and bright colours',
            'Digital brushes',
          ],
        ),
        (
          'What would you like to try next time?',
          [
            'A softer colour palette',
            'More detailed patterns',
            'A brighter design',
          ],
        ),
      ],
    ),
    HobbyKind.makeup => (
      'Makeup Artist',
      [
        (
          'Which makeup look did you enjoy creating?',
          ['Soft and natural', 'Bright and colourful', 'Bold and dramatic'],
        ),
        (
          'Which part was most fun?',
          ['Lip colours', 'Eye shades', 'Blush and glow'],
        ),
        (
          'Which colours did you enjoy?',
          ['Soft neutral shades', 'Warm rosy colours', 'Bright bold colours'],
        ),
        (
          'How did you feel about the finished look?',
          [
            'Natural and comfortable',
            'Creative and colourful',
            'Bold and confident',
          ],
        ),
        (
          'How easy was the look to create?',
          ['Easy to follow', 'A little challenging', 'Fun to experiment with'],
        ),
        (
          'What would you like to try next?',
          [
            'A simple everyday look',
            'A new colour combination',
            'A bold style',
          ],
        ),
      ],
    ),
    HobbyKind.dreamRoom => (
      'Dream Room Designer',
      [
        (
          'Which room design did you enjoy most?',
          ['Cosy and calm', 'Bright and cheerful', 'Modern and simple'],
        ),
        (
          'Which room colours felt right?',
          ['Soft neutrals', 'Fresh greens', 'Playful pastels'],
        ),
        (
          'Which decoration was your favourite?',
          ['Comfy sofa', 'Plants and light', 'Wall art'],
        ),
        (
          'Which room feature did you like best?',
          ['A soft rug and cushions', 'A creative desk', 'A reading nook'],
        ),
        (
          'How did designing your room make you feel?',
          ['Calm and cosy', 'Creative and inspired', 'Proud of my design'],
        ),
        (
          'What would you design next?',
          ['A new colour theme', 'A different room layout', 'More decorations'],
        ),
      ],
    ),
    HobbyKind.garden => (
      'Garden Creator',
      [
        (
          'Which plant did you enjoy choosing?',
          ['Colourful flowers', 'Leafy plants', 'A tiny tree'],
        ),
        (
          'Which garden colours did you like?',
          ['Fresh and green', 'Bright and sunny', 'Quiet and peaceful'],
        ),
        (
          'Which garden decoration was your favourite?',
          ['A flower pot', 'A small garden path', 'A bird feeder'],
        ),
        (
          'What would you enjoy growing next?',
          ['More flowers', 'Leafy plants', 'Herbs or vegetables'],
        ),
        (
          'How did creating a garden make you feel?',
          ['Fresh and relaxed', 'Cheerful and sunny', 'Calm and focused'],
        ),
        (
          'What would you add to your garden next?',
          ['More colourful flowers', 'A cosy bench', 'A spot for butterflies'],
        ),
      ],
    ),
    HobbyKind.cutePet => (
      'Cute Pet Creator',
      [
        ('Which pet did you enjoy creating?', ['Puppy', 'Kitten', 'Bunny']),
        ('Which accessory was your favourite?', ['Bow', 'Cap', 'Scarf']),
        ('What did your pet enjoy doing?', ['Playing', 'Napping', 'Exploring']),
        (
          'Which pet colours did you like best?',
          ['Warm browns', 'Soft pastels', 'Bright colours'],
        ),
        (
          'How did designing your pet make you feel?',
          ['Happy and playful', 'Calm and cosy', 'Creative and proud'],
        ),
        (
          'What would you add for your pet next?',
          ['A cosy bed', 'A fun toy', 'A new accessory'],
        ),
      ],
    ),
  };
  return [
    for (final question in questions.$2)
      _QuizQuestion(question.$1, [
        for (final answer in question.$2) _QuizOption(answer, hobby),
      ]),
  ];
}

String _titleFor(HobbyKind hobby) => switch (hobby) {
  HobbyKind.drawing => 'Drawing',
  HobbyKind.mandala => 'Mandala Art',
  HobbyKind.makeup => 'Makeup Artist',
  HobbyKind.dreamRoom => 'Dream Room Designer',
  HobbyKind.garden => 'Garden Creator',
  HobbyKind.cutePet => 'Cute Pet Creator',
};
