import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../data/saved_artwork.dart';
import '../theme.dart';
import '../widgets/activity_completed_dialog.dart';
import '../widgets/previous_artworks_panel.dart';
import '../widgets/save_shortcut.dart';
import 'home_screen.dart';

class CreatorStudioScreen extends StatefulWidget {
  const CreatorStudioScreen({required this.kind, super.key});

  final HobbyKind kind;

  @override
  State<CreatorStudioScreen> createState() => _CreatorStudioScreenState();
}

class _CreatorStudioScreenState extends State<CreatorStudioScreen> {
  final _canvasKey = GlobalKey();
  Color _theme = const Color(0xFFE0F1EA);
  String _mainChoice = '';
  String _decoration = '';
  bool _saving = false;

  String get _title => switch (widget.kind) {
    HobbyKind.dreamRoom => 'Dream Room Designer',
    HobbyKind.garden => 'Garden Creator',
    HobbyKind.cutePet => 'Cute Pet Creator',
    _ => throw StateError('This hobby does not use the creator studio.'),
  };

  String get _emoji => switch (widget.kind) {
    HobbyKind.dreamRoom => '🛋️',
    HobbyKind.garden => '🌻',
    HobbyKind.cutePet => _mainChoice.isEmpty ? '🐶' : _mainChoice,
    _ => '',
  };

  List<String> get _mainChoices => switch (widget.kind) {
    HobbyKind.dreamRoom => ['🛋️ Sofa', '🛏️ Bed', '🪑 Chair'],
    HobbyKind.garden => ['🌷 Tulips', '🌻 Sunflowers', '🌵 Cactus'],
    HobbyKind.cutePet => ['🐶', '🐱', '🐰'],
    _ => const [],
  };

  List<String> get _decorations => switch (widget.kind) {
    HobbyKind.dreamRoom => ['🪴 Plant', '🖼️ Art', '💡 Lamp', '🪟 Window'],
    HobbyKind.garden => ['🦋 Butterfly', '🌳 Tree', '🌼 Daisies', '🪨 Stones'],
    HobbyKind.cutePet => ['🎀 Bow', '🧢 Cap', '🧣 Scarf', '⭐ Sparkles'],
    _ => const [],
  };

  String get _artworkTitlePrefix => switch (widget.kind) {
    HobbyKind.dreamRoom => 'Dream Room',
    HobbyKind.garden => 'Garden',
    HobbyKind.cutePet => 'Cute Pet',
    _ => _title,
  };

  @override
  Widget build(BuildContext context) {
    return SaveShortcut(
      onSave: _save,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _title,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save'),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
          children: [
            Text(
              'Pick a theme, add your favourite details, and make a design that feels like you.',
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            RepaintBoundary(key: _canvasKey, child: _buildArtwork()),
            const SizedBox(height: 20),
            const Text(
              'Choose a colour theme',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: [
                _themeChoice(const Color(0xFFE0F1EA), 'Mint'),
                _themeChoice(const Color(0xFFFFE7D9), 'Peach'),
                _themeChoice(const Color(0xFFEDE6FF), 'Lavender'),
                _themeChoice(const Color(0xFFFFF0C7), 'Sunshine'),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              widget.kind == HobbyKind.cutePet
                  ? 'Choose your pet'
                  : 'Add details',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final choice in _mainChoices)
                  ChoiceChip(
                    label: Text(choice),
                    selected: _mainChoice == choice,
                    onSelected: (_) => setState(() => _mainChoice = choice),
                  ),
              ],
            ),
            if (widget.kind == HobbyKind.cutePet) ...[
              const SizedBox(height: 18),
              const Text(
                'Dress up your pet',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 10),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final decoration in _decorations)
                  FilterChip(
                    label: Text(decoration),
                    selected: _decoration == decoration,
                    onSelected: (selected) {
                      setState(() => _decoration = selected ? decoration : '');
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save my creation'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Every save keeps a new copy in your profile gallery.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 20),
            const SizedBox(
              height: 250,
              child: PreviousArtworksPanel(horizontal: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeChoice(Color color, String name) {
    return InkWell(
      onTap: () => setState(() => _theme = color),
      borderRadius: BorderRadius.circular(20),
      child: Chip(
        avatar: CircleAvatar(backgroundColor: color),
        label: Text(name),
        side: BorderSide(
          color: _theme == color ? AppColors.lilac : AppColors.border,
          width: _theme == color ? 2 : 1,
        ),
      ),
    );
  }

  Widget _buildArtwork() {
    final background = _theme;
    final centerpiece = _mainChoice.isEmpty
        ? _emoji
        : _mainChoice.split(' ').first;
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.kind == HobbyKind.dreamRoom)
            Positioned(
              left: 18,
              right: 18,
              bottom: 0,
              child: Container(
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFB9A0F5),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(25),
                  ),
                ),
              ),
            ),
          if (widget.kind == HobbyKind.garden)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 76,
                decoration: const BoxDecoration(
                  color: Color(0xFF91C79E),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(25),
                  ),
                ),
              ),
            ),
          Positioned(
            top: 22,
            left: 24,
            child: Text(
              _decoration.isEmpty ? '✨' : _decoration.split(' ').first,
              style: const TextStyle(fontSize: 42),
            ),
          ),
          Positioned(
            top: 18,
            right: 25,
            child: Text(
              widget.kind == HobbyKind.cutePet ? '✨' : '☀️',
              style: const TextStyle(fontSize: 38),
            ),
          ),
          Text(
            centerpiece,
            style: const TextStyle(fontSize: 108),
            textAlign: TextAlign.center,
          ),
          Positioned(
            bottom: 16,
            child: Text(
              _title,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final renderObject = _canvasKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('The creator canvas is not ready to save.');
      }
      final image = await renderObject.toImage(pixelRatio: 2);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) {
        throw StateError('The creation image could not be created.');
      }
      final artwork = await ArtworkGallery.saveArtwork(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        titlePrefix: _artworkTitlePrefix,
      );
      if (!mounted) return;
      final answers = await _askForCheckIn();
      if (answers != null) {
        await ArtworkGallery.saveFeedback(
          artworkId: artwork.id,
          profileId: artwork.profileId,
          enjoyment: answers.$1,
          ease: answers.$2,
        );
      }
      if (!mounted) return;
      await ActivityCompletedDialog.show(context, activity: 'Your $_title');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save creation: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<(String, String)?> _askForCheckIn() async {
    String? enjoyed;
    String? easy;
    return showDialog<(String, String)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('A quick creator check-in'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Did you enjoy creating this?'),
              Wrap(
                spacing: 6,
                children: [
                  for (final answer in ['Yes', 'A little', 'Not today'])
                    ChoiceChip(
                      label: Text(answer),
                      selected: enjoyed == answer,
                      onSelected: (_) => setDialogState(() => enjoyed = answer),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Was it easy to make?'),
              Wrap(
                spacing: 6,
                children: [
                  for (final answer in ['Easy', 'A little tricky'])
                    ChoiceChip(
                      label: Text(answer),
                      selected: easy == answer,
                      onSelected: (_) => setDialogState(() => easy = answer),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Skip'),
            ),
            FilledButton(
              onPressed: enjoyed == null || easy == null
                  ? null
                  : () => Navigator.of(context).pop((enjoyed!, easy!)),
              child: const Text('Save check-in'),
            ),
          ],
        ),
      ),
    );
  }
}
