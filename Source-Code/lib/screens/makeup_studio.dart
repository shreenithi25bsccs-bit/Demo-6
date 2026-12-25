import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../data/daily_challenge.dart';
import '../data/saved_artwork.dart';
import '../theme.dart';
import '../widgets/activity_completed_dialog.dart';
import '../widgets/studio_page_layout.dart';
import '../widgets/save_shortcut.dart';

enum _Cosmetic {
  lipstick,
  eyeshadow,
  eyeliner,
  mascara,
  blush,
  highlighter,
  foundation,
}

class MakeupStudioScreen extends StatefulWidget {
  const MakeupStudioScreen({super.key});

  @override
  State<MakeupStudioScreen> createState() => _MakeupStudioScreenState();
}

class _MakeupStudioScreenState extends State<MakeupStudioScreen> {
  static const _shades = [
    Color(0xFFC93765),
    Color(0xFFE76F8A),
    Color(0xFF9A4E91),
    Color(0xFF8066C8),
    Color(0xFF5E7FB0),
    Color(0xFFDA9B61),
    Color(0xFFCF6F50),
    Color(0xFF895A48),
    Color(0xFF63917B),
    Color(0xFF493A49),
    Color(0xFFEA9DAF),
    Color(0xFFC8A4D8),
    Color(0xFFFFC66E),
    Color(0xFF75C9D0),
    Color(0xFF63917B),
    Color(0xFFEE7695),
    Color(0xFF352E46),
  ];

  static const _foundationShades = [
    Color(0xFFF8E0CC),
    Color(0xFFF1C8A8),
    Color(0xFFE2B28E),
    Color(0xFFC98E68),
    Color(0xFFA86F51),
    Color(0xFF80543F),
    Color(0xFF5E3C30),
  ];

  _Cosmetic _selectedCosmetic = _Cosmetic.lipstick;
  late final DailyCreativeChallenge _today;
  late final Map<_Cosmetic, Color> _look;
  int _selectedThemeIndex = 0;
  final _canvasKey = GlobalKey();

  MakeupTheme get _currentTheme =>
      DailyCreativeChallenge.makeupThemes[_selectedThemeIndex];

  List<Color> get _currentShades =>
      _selectedCosmetic == _Cosmetic.foundation ? _foundationShades : _shades;

  @override
  void initState() {
    super.initState();
    _today = DailyCreativeChallenge.forDate(DateTime.now());
    _selectedThemeIndex = _today.makeupThemeIndex;
    _look = _colorsFor(_currentTheme);
  }

  Map<_Cosmetic, Color> _colorsFor(MakeupTheme theme) => {
    _Cosmetic.lipstick: Color(theme.lipstick),
    _Cosmetic.eyeshadow: Color(theme.eyeshadow),
    _Cosmetic.eyeliner: const Color(0xFF493A49),
    _Cosmetic.mascara: const Color(0xFF352E46),
    _Cosmetic.blush: Color(theme.blush),
    _Cosmetic.highlighter: const Color(0xFFFFC66E),
    _Cosmetic.foundation: const Color(0xFFF1C8A8),
  };

  Future<void> _startNewLook() async {
    final shouldStartNew = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start a fresh makeup look?'),
        content: const Text(
          'The current face will reset to its starter shades. Saved makeup designs stay in My gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep this look'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('New makeup'),
          ),
        ],
      ),
    );
    if (shouldStartNew == true && mounted) {
      setState(() {
        _selectedThemeIndex =
            (_selectedThemeIndex + 1) %
            DailyCreativeChallenge.makeupThemes.length;
        _look.addAll(_colorsFor(_currentTheme));
        _selectedCosmetic = _Cosmetic.lipstick;
      });
    }
  }

  Future<void> _saveLook() async {
    late final SavedArtwork artwork;
    try {
      final renderObject = _canvasKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('The makeup canvas is not ready to save.');
      }
      final image = await renderObject.toImage(pixelRatio: 2);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) {
        throw StateError('The makeup look image could not be created.');
      }

      artwork = await ArtworkGallery.saveArtwork(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        titlePrefix: 'Makeup look ${_currentTheme.name}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved as a new look in My gallery.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save look: $error')));
      return;
    }
    await _askForMakeupCheckIn(artwork);
    if (!mounted) return;
    await ActivityCompletedDialog.show(context, activity: 'Your makeup look');
  }

  Future<void> _askForMakeupCheckIn(SavedArtwork artwork) async {
    const enjoymentChoices = ['Loved it', 'It was fun', 'Not today'];
    const easeChoices = ['Easy', 'A little tricky', 'Not sure'];
    String? enjoyment;
    String? ease;

    final checkIn = await showDialog<_MakeupCheckIn>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('A quick makeup check-in'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Did you enjoy creating this look?'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: enjoymentChoices.map((choice) {
                    return ChoiceChip(
                      selected: enjoyment == choice,
                      label: Text(choice),
                      onSelected: (_) {
                        setDialogState(() => enjoyment = choice);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text('How easy did it feel?'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: easeChoices.map((choice) {
                    return ChoiceChip(
                      selected: ease == choice,
                      label: Text(choice),
                      onSelected: (_) {
                        setDialogState(() => ease = choice);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                const Text(
                  'No pressure—skip if you would rather keep playing.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Skip'),
            ),
            FilledButton(
              onPressed: enjoyment == null || ease == null
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pop(_MakeupCheckIn(enjoyment!, ease!)),
              child: const Text('Save check-in'),
            ),
          ],
        ),
      ),
    );

    if (checkIn == null) return;
    try {
      await ArtworkGallery.saveFeedback(
        artworkId: artwork.id,
        profileId: artwork.profileId,
        enjoyment: checkIn.enjoyment,
        ease: checkIn.ease,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Thanks for checking in.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save check-in: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SaveShortcut(
      onSave: _saveLook,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Makeup play studio',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            FilledButton.icon(
              onPressed: _saveLook,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: _startNewLook,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New makeup'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: StudioPageLayout(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;
              final faceCanvas = SizedBox(
                width: compact
                    ? math.min(constraints.maxWidth - 36, 360.0)
                    : 380,
                height: 440,
                child: RepaintBoundary(
                  key: _canvasKey,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    color: const Color(0xFFFFF8F2),
                    child: CustomPaint(
                      painter: _FacePainter(
                        foundation: _look[_Cosmetic.foundation]!,
                        lipstick: _look[_Cosmetic.lipstick]!,
                        eyeshadow: _look[_Cosmetic.eyeshadow]!,
                        eyeliner: _look[_Cosmetic.eyeliner]!,
                        mascara: _look[_Cosmetic.mascara]!,
                        blush: _look[_Cosmetic.blush]!,
                        highlighter: _look[_Cosmetic.highlighter]!,
                      ),
                    ),
                  ),
                ),
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: compact
                        ? Column(
                            children: [
                              const Text(
                                'Try a shade, change your mind, and play again.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.muted),
                              ),
                              const SizedBox(height: 12),
                              faceCanvas,
                              const SizedBox(height: 14),
                              _controls(),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: Center(child: faceCanvas)),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 24),
                                  child: _controls(),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _controls() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose what to play with',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try eyeshadow, liner, mascara, blush, highlighter, lipstick, or foundation. Mix shades and change them whenever you like.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              "Today's look · ${_currentTheme.name}: ${_currentTheme.prompt}",
              style: const TextStyle(
                color: AppColors.lilac,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _Cosmetic.values.map((cosmetic) {
                return ChoiceChip(
                  selected: cosmetic == _selectedCosmetic,
                  label: Text(_label(cosmetic)),
                  onSelected: (_) =>
                      setState(() => _selectedCosmetic = cosmetic),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text(
              '${_label(_selectedCosmetic)} shades',
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _currentShades.map((color) {
                final selected = _look[_selectedCosmetic] == color;
                return InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _look[_selectedCosmetic] = color),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      border: Border.all(
                        color: selected ? AppColors.ink : AppColors.border,
                        width: selected ? 3 : 1,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 19,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.celebration_outlined,
                    color: AppColors.lilac,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This is your creative playground. Mix shades just because you like them.',
                      style: TextStyle(color: AppColors.ink, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _label(_Cosmetic cosmetic) {
    return switch (cosmetic) {
      _Cosmetic.lipstick => 'Lipstick',
      _Cosmetic.eyeshadow => 'Eyeshadow',
      _Cosmetic.eyeliner => 'Eyeliner',
      _Cosmetic.mascara => 'Mascara',
      _Cosmetic.blush => 'Blush',
      _Cosmetic.highlighter => 'Highlighter',
      _Cosmetic.foundation => 'Foundation',
    };
  }
}

class _FacePainter extends CustomPainter {
  const _FacePainter({
    required this.foundation,
    required this.lipstick,
    required this.eyeshadow,
    required this.eyeliner,
    required this.mascara,
    required this.blush,
    required this.highlighter,
  });

  final Color foundation;
  final Color lipstick;
  final Color eyeshadow;
  final Color eyeliner;
  final Color mascara;
  final Color blush;
  final Color highlighter;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 300, size.height / 400);
    canvas
      ..translate(
        (size.width - 300 * scale) / 2,
        (size.height - 400 * scale) / 2,
      )
      ..scale(scale);

    final hairPaint = Paint()..color = const Color(0xFF493A49);
    final facePaint = Paint()..color = foundation;
    final featurePaint = Paint()
      ..color = const Color(0xFF463A3B)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.2;

    canvas.drawOval(const Rect.fromLTRB(42, 28, 258, 318), hairPaint);
    canvas.drawOval(const Rect.fromLTRB(57, 40, 243, 294), facePaint);
    canvas.drawOval(const Rect.fromLTRB(42, 144, 72, 194), facePaint);
    canvas.drawOval(const Rect.fromLTRB(228, 144, 258, 194), facePaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(124, 265, 176, 350),
        const Radius.circular(22),
      ),
      facePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(75, 337, 225, 405),
        const Radius.circular(55),
      ),
      Paint()..color = const Color(0xFFB9A0F5),
    );

    final eyeShadowPaint = Paint()..color = eyeshadow.withValues(alpha: 0.72);
    final leftShadow = Path()
      ..moveTo(82, 143)
      ..quadraticBezierTo(111, 119, 137, 145)
      ..quadraticBezierTo(112, 159, 86, 151)
      ..close();
    final rightShadow = Path()
      ..moveTo(163, 145)
      ..quadraticBezierTo(189, 119, 218, 143)
      ..quadraticBezierTo(214, 151, 189, 159)
      ..close();
    canvas
      ..drawPath(leftShadow, eyeShadowPaint)
      ..drawPath(rightShadow, eyeShadowPaint);

    final cheekPaint = Paint()..color = blush.withValues(alpha: 0.42);
    canvas
      ..drawOval(const Rect.fromLTRB(73, 177, 123, 208), cheekPaint)
      ..drawOval(const Rect.fromLTRB(177, 177, 227, 208), cheekPaint);

    final highlightPaint = Paint()..color = highlighter.withValues(alpha: 0.6);
    canvas
      ..drawOval(const Rect.fromLTRB(82, 183, 111, 193), highlightPaint)
      ..drawOval(const Rect.fromLTRB(189, 183, 218, 193), highlightPaint)
      ..drawCircle(const Offset(150, 183), 3, highlightPaint);

    final eyeWhite = Paint()..color = const Color(0xFFFFFDF9);
    final pupil = Paint()..color = const Color(0xFF463A3B);
    canvas
      ..drawOval(const Rect.fromLTRB(87, 145, 136, 168), eyeWhite)
      ..drawOval(const Rect.fromLTRB(164, 145, 213, 168), eyeWhite)
      ..drawCircle(const Offset(111, 156), 7, pupil)
      ..drawCircle(const Offset(188, 156), 7, pupil);
    canvas
      ..drawLine(const Offset(84, 139), const Offset(137, 137), featurePaint)
      ..drawLine(const Offset(163, 137), const Offset(216, 139), featurePaint);

    final eyelinerPaint = Paint()
      ..color = eyeliner
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5;
    final mascaraPaint = Paint()
      ..color = mascara
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.8;
    canvas
      ..drawPath(
        Path()
          ..moveTo(84, 153)
          ..quadraticBezierTo(111, 132, 138, 153),
        eyelinerPaint,
      )
      ..drawPath(
        Path()
          ..moveTo(162, 153)
          ..quadraticBezierTo(189, 132, 216, 153),
        eyelinerPaint,
      )
      ..drawLine(const Offset(91, 146), const Offset(86, 140), mascaraPaint)
      ..drawLine(const Offset(101, 141), const Offset(99, 134), mascaraPaint)
      ..drawLine(const Offset(124, 141), const Offset(127, 134), mascaraPaint)
      ..drawLine(const Offset(174, 141), const Offset(171, 134), mascaraPaint)
      ..drawLine(const Offset(198, 141), const Offset(200, 134), mascaraPaint)
      ..drawLine(const Offset(209, 146), const Offset(214, 140), mascaraPaint);

    final nosePaint = Paint()
      ..color = const Color(0xFFBF8F76)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(
      Path()
        ..moveTo(150, 157)
        ..quadraticBezierTo(140, 187, 151, 190),
      nosePaint,
    );

    final lipPath = Path()
      ..moveTo(124, 218)
      ..cubicTo(134, 207, 143, 210, 150, 216)
      ..cubicTo(158, 209, 169, 207, 177, 218)
      ..cubicTo(170, 235, 158, 242, 150, 243)
      ..cubicTo(139, 241, 129, 234, 124, 218)
      ..close();
    canvas.drawPath(lipPath, Paint()..color = lipstick);
    canvas.drawLine(
      const Offset(130, 219),
      const Offset(170, 219),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.56)
        ..strokeWidth = 1.4,
    );

    final sparklePaint = Paint()..color = const Color(0xFFE3B760);
    canvas
      ..drawCircle(const Offset(80, 89), 3, sparklePaint)
      ..drawCircle(const Offset(219, 87), 3, sparklePaint)
      ..drawCircle(const Offset(234, 242), 2, sparklePaint);
  }

  @override
  bool shouldRepaint(covariant _FacePainter oldDelegate) {
    return oldDelegate.foundation != foundation ||
        oldDelegate.lipstick != lipstick ||
        oldDelegate.eyeshadow != eyeshadow ||
        oldDelegate.eyeliner != eyeliner ||
        oldDelegate.mascara != mascara ||
        oldDelegate.blush != blush ||
        oldDelegate.highlighter != highlighter;
  }
}

class _MakeupCheckIn {
  const _MakeupCheckIn(this.enjoyment, this.ease);

  final String enjoyment;
  final String ease;
}
