import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/local_profiles.dart';
import '../theme.dart';
import 'home_screen.dart';

class HobbyDetailScreen extends StatefulWidget {
  const HobbyDetailScreen({
    required this.kind,
    required this.onStart,
    super.key,
  });

  final HobbyKind kind;
  final VoidCallback onStart;

  @override
  State<HobbyDetailScreen> createState() => _HobbyDetailScreenState();
}

class _HobbyDetailScreenState extends State<HobbyDetailScreen> {
  late Future<void> _loadFuture;
  Set<int> _completedDays = {};
  Set<int> _checkedSupplies = {};

  _HobbyDetails get _details => _detailsFor(widget.kind);

  String get _storageBase =>
      'hobby_hunt_challenge_${LocalProfiles.current.value.id}_${widget.kind.name}';

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadProgress();
  }

  Future<void> _loadProgress() async {
    final preferences = await SharedPreferences.getInstance();
    final completed = preferences.getStringList('${_storageBase}_days') ?? [];
    final supplies =
        preferences.getStringList('${_storageBase}_supplies') ?? [];
    if (!mounted) return;
    setState(() {
      _completedDays = completed.map(int.parse).toSet();
      _checkedSupplies = supplies.map(int.parse).toSet();
    });
  }

  Future<void> _toggleDay(int index, bool checked) async {
    final previous = _completedDays;
    final updated = Set<int>.from(previous);
    checked ? updated.add(index) : updated.remove(index);
    setState(() => _completedDays = updated);
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setStringList(
        '${_storageBase}_days',
        updated.map((value) => '$value').toList(),
      );
      if (!saved) throw StateError('Challenge progress could not be saved.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _completedDays = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save challenge progress: $error')),
      );
    }
  }

  Future<void> _toggleSupply(int index, bool checked) async {
    final previous = _checkedSupplies;
    final updated = Set<int>.from(previous);
    checked ? updated.add(index) : updated.remove(index);
    setState(() => _checkedSupplies = updated);
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setStringList(
        '${_storageBase}_supplies',
        updated.map((value) => '$value').toList(),
      );
      if (!saved) throw StateError('Starter list could not be saved.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _checkedSupplies = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save starter list: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_details.title)),
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load your challenge progress.'),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    TextButton(
                      onPressed: () => setState(() {
                        _loadFuture = _loadProgress();
                      }),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final progress = _completedDays.length / _details.challenge.length;
          return LayoutBuilder(
            builder: (context, constraints) {
              final padding = constraints.maxWidth < 600 ? 20.0 : 32.0;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(padding, 10, padding, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _intro(progress),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              widget.onStart();
                            },
                            icon: const Icon(Icons.brush_rounded),
                            label: Text('Open ${_details.title} studio'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _sectionTitle(
                          'Cheap starter list',
                          'Start for ₹0 — use what you already have.',
                          Icons.shopping_bag_outlined,
                        ),
                        const SizedBox(height: 10),
                        Card(
                          child: Column(
                            children: [
                              for (
                                var index = 0;
                                index < _details.supplies.length;
                                index++
                              )
                                CheckboxListTile(
                                  value: _checkedSupplies.contains(index),
                                  onChanged: (value) =>
                                      _toggleSupply(index, value ?? false),
                                  title: Text(_details.supplies[index].name),
                                  secondary: Text(
                                    _details.supplies[index].cost,
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    const Icon(Icons.savings_rounded, size: 17),
                                    const SizedBox(width: 7),
                                    Text('Full list ≈ ${_details.totalCost}'),
                                    const Spacer(),
                                    const Flexible(
                                      child: Text(
                                        'Start for ₹0 if you have these at home',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        _sectionTitle(
                          '7-day beginner challenge',
                          'One tiny step a day. 10–20 minutes is all you need.',
                          Icons.flag_outlined,
                        ),
                        const SizedBox(height: 10),
                        for (
                          var index = 0;
                          index < _details.challenge.length;
                          index++
                        )
                          Card(
                            child: CheckboxListTile(
                              value: _completedDays.contains(index),
                              onChanged: (value) =>
                                  _toggleDay(index, value ?? false),
                              title: Text(
                                _details.challenge[index].title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                'Day ${index + 1} · 10–20 min\n${_details.challenge[index].prompt}',
                              ),
                              secondary: CircleAvatar(
                                backgroundColor: _completedDays.contains(index)
                                    ? AppColors.mint
                                    : AppColors.lavender,
                                child: Text('${index + 1}'),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _intro(double progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _details.color,
        border: Border.all(color: _details.color.withValues(alpha: 0.9)),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: Colors.white.withValues(alpha: 0.65),
                child: Text(
                  _details.emoji,
                  style: const TextStyle(fontSize: 32),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _details.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _details.subtitle,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(_details.description),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final tag in _details.tags)
                Chip(
                  backgroundColor: Colors.white.withValues(alpha: 0.75),
                  label: Text(tag),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Your progress',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text('${_completedDays.length} / 7 days'),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress, minHeight: 7),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.ink),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(subtitle, style: const TextStyle(color: AppColors.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _HobbyDetails {
  const _HobbyDetails({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.emoji,
    required this.color,
    required this.tags,
    required this.totalCost,
    required this.supplies,
    required this.challenge,
  });

  final String title;
  final String subtitle;
  final String description;
  final String emoji;
  final Color color;
  final List<String> tags;
  final String totalCost;
  final List<_StarterSupply> supplies;
  final List<_ChallengeStep> challenge;
}

class _StarterSupply {
  const _StarterSupply(this.name, this.cost);
  final String name;
  final String cost;
}

class _ChallengeStep {
  const _ChallengeStep(this.title, this.prompt);
  final String title;
  final String prompt;
}

_HobbyDetails _detailsFor(HobbyKind kind) {
  final commonSteps = switch (kind) {
    HobbyKind.drawing => const [
      _ChallengeStep('Meet Your Pencil', 'Draw five lines and circles.'),
      _ChallengeStep('Draw Something Nearby', 'Choose one small object.'),
      _ChallengeStep('Make a Tiny Pattern', 'Repeat one shape or mark.'),
      _ChallengeStep('Try a New View', 'Draw from above or below.'),
      _ChallengeStep('Add a Little Colour', 'Use two colours you like.'),
      _ChallengeStep('Create a Mini Scene', 'Combine a few simple shapes.'),
      _ChallengeStep('Celebrate Your Sketch', 'Make one final doodle.'),
    ],
    HobbyKind.mandala => const [
      _ChallengeStep(
        'Choose Your Colours',
        'Pick three colours that feel good.',
      ),
      _ChallengeStep('Start in the Centre', 'Colour one small shape slowly.'),
      _ChallengeStep('Find a Rhythm', 'Repeat a colour around the circle.'),
      _ChallengeStep(
        'Add a New Shade',
        'Try a colour you do not usually choose.',
      ),
      _ChallengeStep('Notice the Details', 'Fill a few tiny spaces.'),
      _ChallengeStep('Make It Yours', 'Choose your own colour pattern.'),
      _ChallengeStep('Pause and Enjoy', 'Finish any section you like.'),
    ],
    HobbyKind.makeup => const [
      _ChallengeStep('Pick a Mood', 'Choose a colour for today.'),
      _ChallengeStep('Try a Lip Colour', 'Test a shade on the face canvas.'),
      _ChallengeStep('Add an Eye Shade', 'Pick a soft or bold colour.'),
      _ChallengeStep('Try a Blush', 'Place a little colour on the cheeks.'),
      _ChallengeStep('Mix Two Shades', 'Combine colours in a new way.'),
      _ChallengeStep('Create a Theme', 'Make a look inspired by a season.'),
      _ChallengeStep('Save Your Favourite', 'Finish and save your look.'),
    ],
    HobbyKind.dreamRoom => const [
      _ChallengeStep('Pick Your Room Vibe', 'Choose a feeling for your room.'),
      _ChallengeStep(
        'Choose a Colour Theme',
        'Pick two colours that feel cosy.',
      ),
      _ChallengeStep(
        'Place the Big Furniture',
        'Start with a bed, sofa or chair.',
      ),
      _ChallengeStep('Add a Little Light', 'Try a lamp or bright window.'),
      _ChallengeStep('Bring in Nature', 'Add a plant or flower.'),
      _ChallengeStep('Make It Personal', 'Add art or a favourite decoration.'),
      _ChallengeStep(
        'Save Your Dream Room',
        'Look around and save your design.',
      ),
    ],
    HobbyKind.garden => const [
      _ChallengeStep('Pick a Garden Mood', 'Choose a colour palette.'),
      _ChallengeStep(
        'Choose Your First Plant',
        'Start with one flower or leaf.',
      ),
      _ChallengeStep(
        'Add a Bright Bloom',
        'Try a flower that makes you smile.',
      ),
      _ChallengeStep('Make a Green Corner', 'Add a leafy plant or tree.'),
      _ChallengeStep('Invite a Visitor', 'Add a butterfly or bird.'),
      _ChallengeStep('Add a Garden Path', 'Arrange stones or small details.'),
      _ChallengeStep('Save Your Happy Garden', 'Finish and save the garden.'),
    ],
    HobbyKind.cutePet => const [
      _ChallengeStep('Choose Your Pet', 'Pick a puppy, kitten or bunny.'),
      _ChallengeStep('Pick a Coat Colour', 'Choose a colour that feels fun.'),
      _ChallengeStep('Give It a Name', 'Think of a name for your new friend.'),
      _ChallengeStep('Choose an Accessory', 'Try a bow, cap or scarf.'),
      _ChallengeStep('Add a Favourite Toy', 'Pick a playful extra detail.'),
      _ChallengeStep('Make a Cute Scene', 'Add a background and sparkle.'),
      _ChallengeStep('Save Your New Friend', 'Finish and save your pet.'),
    ],
  };
  final details = switch (kind) {
    HobbyKind.drawing => (
      'Drawing',
      'Doodle, sketch and let your pencil wander.',
      'Pick a pencil and make a little drawing — there is no right way to begin.',
      '🎨',
      AppColors.peach,
      ['Relaxing', 'Easy start', '10–20 min'],
      '₹115',
      const [
        _StarterSupply('Paper (or any notebook)', '₹0 at home'),
        _StarterSupply('Pencil', '₹10'),
        _StarterSupply('Eraser', '₹5'),
        _StarterSupply('Colour pencils (optional)', '₹100'),
      ],
    ),
    HobbyKind.mandala => (
      'Mandala Art',
      'Circle, repeat, relax.',
      'Fill a pattern at your own pace and notice how the colours feel.',
      '🌸',
      AppColors.lavender,
      ['Calming', 'Focused', '15–20 min'],
      '₹75',
      const [
        _StarterSupply('Any paper', '₹0 at home'),
        _StarterSupply('Pencil', '₹10'),
        _StarterSupply('Colour pencils (optional)', '₹65'),
      ],
    ),
    HobbyKind.makeup => (
      'Makeup Artist',
      'Play with colour, find your glow.',
      'Try a look on the friendly face canvas — all digital, no products needed.',
      '💄',
      AppColors.peach,
      ['Playful', 'Confidence', '5–20 min'],
      '₹170',
      const [
        _StarterSupply('Your imagination', '₹0 at home'),
        _StarterSupply('Mirror (optional)', '₹0 at home'),
        _StarterSupply('Lip colour', '₹80'),
        _StarterSupply('Eye and cheek colours', '₹90'),
      ],
    ),
    HobbyKind.dreamRoom => (
      'Dream Room Designer',
      'Design a cosy little room that feels like you.',
      'Pick a colour theme, add your favourite decorations and build a tiny dream room — no budget and no rules, just imagination.',
      '🛋️',
      AppColors.mint,
      ['Cosy', 'Creative', '10–15 min'],
      '₹90',
      const [
        _StarterSupply('Your imagination', '₹0 at home'),
        _StarterSupply('Paper to sketch room ideas', '₹0 at home'),
        _StarterSupply('Pencil for quick plans', '₹10'),
        _StarterSupply('Colour pencils (optional)', '₹80'),
      ],
    ),
    HobbyKind.garden => (
      'Garden Creator',
      'Grow a happy little garden full of colour.',
      'Pick plants, colours and garden details to make a cheerful little space.',
      '🌻',
      AppColors.mint,
      ['Fresh', 'Calming', '10–15 min'],
      '₹90',
      const [
        _StarterSupply('Your imagination', '₹0 at home'),
        _StarterSupply('Paper for a garden plan', '₹0 at home'),
        _StarterSupply('Pencil', '₹10'),
        _StarterSupply('Colour pencils (optional)', '₹80'),
      ],
    ),
    HobbyKind.cutePet => (
      'Cute Pet Creator',
      'Create an adorable pet and dress it up.',
      'Pick a pet, choose a colour and dress up your new friend with cute extras.',
      '🐶',
      AppColors.peach,
      ['Playful', 'Confidence', '5–20 min'],
      '₹90',
      const [
        _StarterSupply('Your imagination', '₹0 at home'),
        _StarterSupply('Paper for pet ideas', '₹0 at home'),
        _StarterSupply('Pencil', '₹10'),
        _StarterSupply('Colour pencils (optional)', '₹80'),
      ],
    ),
  };
  return _HobbyDetails(
    title: details.$1,
    subtitle: details.$2,
    description: details.$3,
    emoji: details.$4,
    color: details.$5,
    tags: details.$6,
    totalCost: details.$7,
    supplies: details.$8,
    challenge: commonSteps,
  );
}
