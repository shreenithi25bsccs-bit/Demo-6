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

class _MandalaDesign {
  const _MandalaDesign(this.name, this.petals, this.rings, this.description);

  final String name;
  final int petals;
  final int rings;
  final String description;
}

class MandalaStudioScreen extends StatefulWidget {
  const MandalaStudioScreen({super.key});

  @override
  State<MandalaStudioScreen> createState() => _MandalaStudioScreenState();
}

class _MandalaStudioScreenState extends State<MandalaStudioScreen> {
  static const _designs = [
    _MandalaDesign('Lotus Bloom', 8, 4, 'Wide petals with a quiet center'),
    _MandalaDesign('Daisy Garden', 12, 3, 'Simple daisy petals to color'),
    _MandalaDesign('Sunflower', 16, 4, 'A sunny flower with many petals'),
    _MandalaDesign('Cherry Blossom', 10, 4, 'Soft, rounded blossom layers'),
    _MandalaDesign('Rose Garden', 9, 5, 'A detailed flower with five rings'),
    _MandalaDesign('Wildflowers', 18, 4, 'A lively ring of small petals'),
    _MandalaDesign('Leafy Bloom', 14, 5, 'Petals and leafy-looking layers'),
    _MandalaDesign('Star Flower', 12, 5, 'Pointed petals in a bright pattern'),
  ];

  int _selectedDesign = 0;
  late final DailyCreativeChallenge _today;
  Color _selectedColor = AppColors.lilac;
  final Map<int, Color> _filledCells = {};
  final _canvasKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _today = DailyCreativeChallenge.forDate(DateTime.now());
    _selectedDesign = _today.mandalaIndex;
  }

  void _fillCell(Offset position, Size size) {
    final design = _designs[_selectedDesign];
    final center = Offset(size.width / 2, size.height / 2);
    final offset = position - center;
    final radius = math.min(size.width, size.height) * 0.43;
    final distance = offset.distance;
    if (distance >= radius) return;

    final ringWidth = radius / design.rings;
    final ring = (distance / ringWidth).floor().clamp(0, design.rings - 1);
    final angle =
        (math.atan2(offset.dy, offset.dx) + math.pi * 2) % (math.pi * 2);
    final petal = (angle / (math.pi * 2) * design.petals).floor();
    final cell = ring * design.petals + petal;
    if (_filledCells[cell] == _selectedColor) return;
    setState(() => _filledCells[cell] = _selectedColor);
  }

  Future<void> _startNewMandala() async {
    final shouldStartNew = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start a new mandala?'),
        content: const Text(
          'Your current coloring will be cleared. Anything already saved stays in My gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep this one'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('New mandala'),
          ),
        ],
      ),
    );
    if (shouldStartNew == true && mounted) {
      setState(() {
        _selectedDesign = (_selectedDesign + 1) % _designs.length;
        _filledCells.clear();
      });
    }
  }

  Future<void> _saveMandala() async {
    late final SavedArtwork artwork;
    try {
      final renderObject = _canvasKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('The mandala canvas is not ready to save.');
      }
      final image = await renderObject.toImage(pixelRatio: 2);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) {
        throw StateError('The mandala image could not be created.');
      }

      artwork = await ArtworkGallery.saveArtwork(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        titlePrefix: 'Mandala ${_designs[_selectedDesign].name}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved as a new mandala in My gallery.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save mandala: $error')));
      return;
    }
    await _askForMandalaCheckIn(artwork);
    if (!mounted) return;
    await ActivityCompletedDialog.show(context, activity: 'Your mandala');
  }

  Future<void> _askForMandalaCheckIn(SavedArtwork artwork) async {
    const colorChoices = ['Warm', 'Cool', 'Soft', 'Bright', 'A mix'];
    const relaxationChoices = ['Very relaxed', 'A little', 'Not much'];
    const enjoymentChoices = ['A lot', 'Some', 'Not today'];
    String? colorChoice;
    String? relaxation;
    String? enjoyment;

    final checkIn = await showDialog<_MandalaCheckIn>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Mandala check-in'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Which colors did you enjoy using?'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: colorChoices.map((choice) {
                      return ChoiceChip(
                        selected: colorChoice == choice,
                        label: Text(choice),
                        onSelected: (_) {
                          setDialogState(() => colorChoice = choice);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('How relaxed did you feel?'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: relaxationChoices.map((choice) {
                      return ChoiceChip(
                        selected: relaxation == choice,
                        label: Text(choice),
                        onSelected: (_) {
                          setDialogState(() => relaxation = choice);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('How much did you enjoy the activity?'),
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
                  const SizedBox(height: 10),
                  const Text(
                    'No right answers. You can skip this anytime.',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Skip'),
            ),
            FilledButton(
              onPressed:
                  colorChoice == null || relaxation == null || enjoyment == null
                  ? null
                  : () => Navigator.of(context).pop(
                      _MandalaCheckIn(colorChoice!, relaxation!, enjoyment!),
                    ),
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
        colorChoice: checkIn.colorChoice,
        relaxation: checkIn.relaxation,
        enjoyment: checkIn.enjoyment,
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
      onSave: _saveMandala,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Mandala garden',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: _saveMandala,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save'),
              ),
            ),
          ],
        ),
        body: StudioPageLayout(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final canvasSize = math.min(constraints.maxWidth - 36, 500.0);
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      children: [
                        const Text(
                          'Choose a flower design, then tap or drag to color its petals. There is no wrong way to make art.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Today's challenge · ${DailyCreativeChallenge.mandalaNames[_today.mandalaIndex]}: ${_today.mandalaPrompt}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.lilac,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Choose a flower pattern',
                            style: TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(_designs.length, (index) {
                            final design = _designs[index];
                            return ChoiceChip(
                              selected: _selectedDesign == index,
                              label: Text(design.name),
                              avatar: const Icon(
                                Icons.local_florist_outlined,
                                size: 17,
                              ),
                              onSelected: (_) {
                                setState(() {
                                  _selectedDesign = index;
                                  _filledCells.clear();
                                });
                              },
                            );
                          }),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _designs[_selectedDesign].description,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: _startNewMandala,
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text('New mandala'),
                        ),
                        const SizedBox(height: 16),
                        if (canvasSize > 0)
                          RepaintBoundary(
                            key: _canvasKey,
                            child: SizedBox.square(
                              dimension: canvasSize,
                              child: Card(
                                clipBehavior: Clip.antiAlias,
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: LayoutBuilder(
                                    builder: (context, canvasConstraints) {
                                      final size = Size(
                                        canvasConstraints.maxWidth,
                                        canvasConstraints.maxHeight,
                                      );
                                      return GestureDetector(
                                        key: const ValueKey('mandala-canvas'),
                                        behavior: HitTestBehavior.opaque,
                                        onPanDown: (details) => _fillCell(
                                          details.localPosition,
                                          size,
                                        ),
                                        onPanUpdate: (details) => _fillCell(
                                          details.localPosition,
                                          size,
                                        ),
                                        child: CustomPaint(
                                          key: const ValueKey(
                                            'mandala-pattern',
                                          ),
                                          size: size,
                                          painter: _MandalaPainter(
                                            design: _designs[_selectedDesign],
                                            filledCells: Map.of(_filledCells),
                                            centerColor: _selectedColor,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 18),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'Choose your colors',
                                  style: TextStyle(
                                    color: AppColors.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 12,
                                  runSpacing: 10,
                                  children: AppColors.palette.map((color) {
                                    return InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () => setState(
                                        () => _selectedColor = color,
                                      ),
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: color == _selectedColor
                                                ? AppColors.ink
                                                : AppColors.border,
                                            width: color == _selectedColor
                                                ? 2.5
                                                : 1,
                                          ),
                                        ),
                                        child: color == _selectedColor
                                            ? Icon(
                                                Icons.check_rounded,
                                                size: 17,
                                                color:
                                                    color.computeLuminance() >
                                                        0.55
                                                    ? AppColors.ink
                                                    : Colors.white,
                                              )
                                            : null,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: _filledCells.isEmpty
                              ? null
                              : () => setState(_filledCells.clear),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Start this pattern again'),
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
}

class _MandalaPainter extends CustomPainter {
  const _MandalaPainter({
    required this.design,
    required this.filledCells,
    required this.centerColor,
  });

  final _MandalaDesign design;
  final Map<int, Color> filledCells;
  final Color centerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) * 0.43;
    final ringWidth = maxRadius / design.rings;
    final sweep = math.pi * 2 / design.petals;
    final outline = Paint()
      ..color = const Color(0xFFD7CCEA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (var ring = 0; ring < design.rings; ring++) {
      final innerRadius = ring * ringWidth;
      final outerRadius = (ring + 1) * ringWidth;
      for (var petal = 0; petal < design.petals; petal++) {
        final start = petal * sweep - math.pi / 2;
        final cellIndex = ring * design.petals + petal;
        final path = _petalPath(center, innerRadius, outerRadius, start, sweep);
        canvas.drawPath(
          path,
          Paint()
            ..color = filledCells[cellIndex] ?? const Color(0xFFFFFCF8)
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(path, outline);
      }
    }

    canvas.drawCircle(
      center,
      math.max(5, ringWidth * 0.14),
      Paint()..color = centerColor,
    );
    canvas.drawCircle(center, math.max(5, ringWidth * 0.14), outline);

    final dotPaint = Paint()
      ..color = const Color(0xFFD8C9AE)
      ..style = PaintingStyle.fill;
    for (var petal = 0; petal < design.petals; petal++) {
      final angle = petal * sweep - math.pi / 2;
      final dotCenter =
          center +
          Offset(math.cos(angle), math.sin(angle)) *
              (maxRadius + ringWidth * 0.08);
      canvas.drawCircle(dotCenter, 2.4, dotPaint);
    }
  }

  Path _petalPath(
    Offset center,
    double innerRadius,
    double outerRadius,
    double start,
    double sweep,
  ) {
    Offset point(double radius, double angle) =>
        center + Offset(math.cos(angle), math.sin(angle)) * radius;

    final middle = start + sweep / 2;
    final ringWidth = outerRadius - innerRadius;
    final rootRadius = innerRadius + ringWidth * 0.1;
    final tipRadius = outerRadius - ringWidth * 0.1;
    final shoulderRadius = innerRadius + ringWidth * 0.66;
    final halfSpread = sweep * 0.43;
    final root = point(rootRadius, middle);
    final tip = point(tipRadius, middle);

    return Path()
      ..moveTo(root.dx, root.dy)
      ..cubicTo(
        point(shoulderRadius, middle - halfSpread).dx,
        point(shoulderRadius, middle - halfSpread).dy,
        point(tipRadius - ringWidth * 0.18, middle - halfSpread).dx,
        point(tipRadius - ringWidth * 0.18, middle - halfSpread).dy,
        tip.dx,
        tip.dy,
      )
      ..cubicTo(
        point(tipRadius - ringWidth * 0.18, middle + halfSpread).dx,
        point(tipRadius - ringWidth * 0.18, middle + halfSpread).dy,
        point(shoulderRadius, middle + halfSpread).dx,
        point(shoulderRadius, middle + halfSpread).dy,
        root.dx,
        root.dy,
      )
      ..close();
  }

  @override
  bool shouldRepaint(covariant _MandalaPainter oldDelegate) {
    return oldDelegate.design != design ||
        oldDelegate.centerColor != centerColor ||
        oldDelegate.filledCells.length != filledCells.length ||
        oldDelegate.filledCells.entries.any(
          (entry) => oldDelegate.filledCells[entry.key] != entry.value,
        );
  }
}

class _MandalaCheckIn {
  const _MandalaCheckIn(this.colorChoice, this.relaxation, this.enjoyment);

  final String colorChoice;
  final String relaxation;
  final String enjoyment;
}
