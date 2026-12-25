import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../data/saved_artwork.dart';
import '../theme.dart';
import '../widgets/activity_completed_dialog.dart';
import '../widgets/save_shortcut.dart';
import '../widgets/studio_page_layout.dart';

enum DrawingTool { pencil, brush, eraser }

class DrawingStroke {
  DrawingStroke({
    required this.color,
    required this.width,
    required Offset start,
  }) : points = [start];

  final Color color;
  final double width;
  final List<Offset> points;
}

class DrawingStudioScreen extends StatefulWidget {
  const DrawingStudioScreen({super.key});

  @override
  State<DrawingStudioScreen> createState() => _DrawingStudioScreenState();
}

class _DrawingStudioScreenState extends State<DrawingStudioScreen> {
  final _canvasKey = GlobalKey();
  final List<DrawingStroke> _strokes = [];
  DrawingTool _tool = DrawingTool.pencil;
  Color _selectedColor = AppColors.ink;
  double _brushSize = 12;

  void _startStroke(DragStartDetails details) {
    setState(() {
      _strokes.add(
        DrawingStroke(
          color: _tool == DrawingTool.eraser ? Colors.white : _selectedColor,
          width: _tool == DrawingTool.pencil ? 2.5 : _brushSize,
          start: details.localPosition,
        ),
      );
    });
  }

  void _continueStroke(DragUpdateDetails details) {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.last.points.add(details.localPosition));
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.removeLast());
  }

  Future<void> _clearCanvas() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start with a fresh page?'),
        content: const Text(
          'This clears the current canvas. Saved drawings stay in your gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep drawing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear canvas'),
          ),
        ],
      ),
    );
    if (shouldClear == true && mounted) setState(_strokes.clear);
  }

  Future<void> _saveDrawing() async {
    late final SavedArtwork artwork;
    try {
      final renderObject = _canvasKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('The drawing canvas is not ready to save.');
      }
      final image = await renderObject.toImage(pixelRatio: 2);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) {
        throw StateError('The drawing image could not be created.');
      }

      artwork = await ArtworkGallery.saveArtwork(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        titlePrefix: 'Drawing',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved as a new drawing in My gallery.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save drawing: $error')));
      return;
    }
    await _askForDrawingCheckIn(artwork);
    if (!mounted) return;
    await ActivityCompletedDialog.show(context, activity: 'Your drawing');
  }

  Future<void> _askForDrawingCheckIn(SavedArtwork artwork) async {
    const feelings = ['Calm', 'Happy', 'Focused', 'Restless', 'Something else'];
    const enjoymentOptions = ['Yes', 'A little', 'Not today'];
    String? feeling;
    String? enjoyment;

    final checkIn = await showDialog<_DrawingCheckIn>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('A tiny drawing check-in'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('How did drawing feel?'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: feelings.map((option) {
                      return ChoiceChip(
                        selected: feeling == option,
                        label: Text(option),
                        onSelected: (_) =>
                            setDialogState(() => feeling = option),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  const Text('Did you enjoy it?'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: enjoymentOptions.map((option) {
                      return ChoiceChip(
                        selected: enjoyment == option,
                        label: Text(option),
                        onSelected: (_) =>
                            setDialogState(() => enjoyment = option),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'No right answer. You can skip this anytime.',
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
              onPressed: feeling == null || enjoyment == null
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pop(_DrawingCheckIn(feeling!, enjoyment!)),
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
        mood: checkIn.feeling,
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

  Future<void> _chooseColor() async {
    const extendedPalette = [
      ...AppColors.palette,
      Color(0xFF172A3A),
      Color(0xFF59656F),
      Color(0xFF8F7A6A),
      Color(0xFFE3BDA8),
      Color(0xFFFBF1D7),
      Color(0xFFD85A6A),
      Color(0xFF8E3F71),
      Color(0xFF4B6A54),
      Color(0xFFB9C987),
      Color(0xFF377C78),
      Color(0xFF4262A5),
      Color(0xFF9BC3E0),
    ];

    final color = await showDialog<Color>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pick a color'),
        content: SizedBox(
          width: 320,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: extendedPalette.map((color) {
              return _ColorDot(
                color: color,
                selected: color == _selectedColor,
                onTap: () => Navigator.of(context).pop(color),
              );
            }).toList(),
          ),
        ),
      ),
    );
    if (color != null) setState(() => _selectedColor = color);
  }

  @override
  Widget build(BuildContext context) {
    return SaveShortcut(
      onSave: _saveDrawing,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Drawing studio',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: _saveDrawing,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save'),
              ),
            ),
          ],
        ),
        body: StudioPageLayout(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth > 900
                  ? 820.0
                  : constraints.maxWidth - 32;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          runSpacing: 8,
                          children: [
                            const Text(
                              'A comfy little corner to make something.',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 15,
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _clearCanvas,
                              icon: const Icon(Icons.add_rounded, size: 19),
                              label: const Text('New drawing'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _toolbar(),
                        const SizedBox(height: 14),
                        RepaintBoundary(
                          key: _canvasKey,
                          child: AspectRatio(
                            aspectRatio: 1.35,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.ink.withValues(
                                      alpha: 0.04,
                                    ),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onPanStart: _startStroke,
                                onPanUpdate: _continueStroke,
                                child: CustomPaint(
                                  painter: _DrawingPainter(
                                    List.unmodifiable(_strokes),
                                  ),
                                  size: Size.infinite,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Center(
                          child: Text(
                            'Use your mouse or finger to draw. There is no wrong way.',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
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

  Widget _toolbar() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _ToolButton(
                  label: 'Pencil',
                  icon: Icons.edit_outlined,
                  selected: _tool == DrawingTool.pencil,
                  onPressed: () => setState(() => _tool = DrawingTool.pencil),
                ),
                _ToolButton(
                  label: 'Brush',
                  icon: Icons.brush_outlined,
                  selected: _tool == DrawingTool.brush,
                  onPressed: () => setState(() => _tool = DrawingTool.brush),
                ),
                _ToolButton(
                  label: 'Eraser',
                  icon: Icons.auto_fix_normal_outlined,
                  selected: _tool == DrawingTool.eraser,
                  onPressed: () => setState(() => _tool = DrawingTool.eraser),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Undo last stroke',
                  onPressed: _strokes.isEmpty ? null : _undo,
                  icon: const Icon(Icons.undo_rounded),
                ),
                IconButton(
                  tooltip: 'Clear canvas',
                  onPressed: _strokes.isEmpty ? null : _clearCanvas,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_tool != DrawingTool.eraser)
              Wrap(
                spacing: 9,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Color',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  ...AppColors.palette
                      .take(8)
                      .map(
                        (color) => _ColorDot(
                          color: color,
                          selected: color == _selectedColor,
                          onTap: () => setState(() => _selectedColor = color),
                        ),
                      ),
                  OutlinedButton.icon(
                    onPressed: _chooseColor,
                    icon: const Icon(Icons.palette_outlined, size: 17),
                    label: const Text('More'),
                  ),
                ],
              ),
            if (_tool != DrawingTool.pencil) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text(
                    'Brush size',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      min: 3,
                      max: 36,
                      divisions: 11,
                      value: _brushSize,
                      label: _brushSize.round().toString(),
                      onChanged: (value) => setState(() => _brushSize = value),
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    child: Text(
                      '${_brushSize.round()}',
                      textAlign: TextAlign.end,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(this.strokes);

  final List<DrawingStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        canvas.drawCircle(
          stroke.points.first,
          stroke.width / 2,
          Paint()..color = stroke.color,
        );
        continue;
      }

      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return selected
        ? FilledButton.tonalIcon(
            onPressed: onPressed,
            icon: Icon(icon, size: 18),
            label: Text(label),
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 18),
            label: Text(label),
          );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.border,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: selected
            ? Icon(
                Icons.check_rounded,
                size: 16,
                color: color.computeLuminance() > 0.55
                    ? AppColors.ink
                    : Colors.white,
              )
            : null,
      ),
    );
  }
}

class _DrawingCheckIn {
  const _DrawingCheckIn(this.feeling, this.enjoyment);

  final String feeling;
  final String enjoyment;
}
