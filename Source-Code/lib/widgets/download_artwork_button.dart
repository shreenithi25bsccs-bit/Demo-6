import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/saved_artwork.dart';
import '../services/download_artwork.dart';

class DownloadArtworkButton extends StatelessWidget {
  const DownloadArtworkButton({required this.artwork, super.key});

  final SavedArtwork artwork;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Download PNG',
      onPressed: () => _download(context),
      icon: const Icon(Icons.download_outlined),
    );
  }

  Future<void> _download(BuildContext context) async {
    try {
      final category = artwork.title.startsWith('Mandala ')
          ? 'mandala'
          : artwork.title.startsWith('Makeup look ')
          ? 'makeup'
          : 'drawing';
      await downloadArtwork(
        artwork.imageBytes,
        filename: 'hobbyhunt-$category-${artwork.id}.png',
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Artwork download started.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not download artwork: $error')),
      );
    }
  }
}
