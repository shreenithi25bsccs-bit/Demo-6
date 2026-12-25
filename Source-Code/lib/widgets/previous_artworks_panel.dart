import 'package:material_ui/material_ui.dart';

import '../data/local_profiles.dart';
import '../data/saved_artwork.dart';
import '../theme.dart';
import 'download_artwork_button.dart';

class PreviousArtworksPanel extends StatefulWidget {
  const PreviousArtworksPanel({required this.horizontal, super.key});

  final bool horizontal;

  @override
  State<PreviousArtworksPanel> createState() => _PreviousArtworksPanelState();
}

class _PreviousArtworksPanelState extends State<PreviousArtworksPanel> {
  late Future<List<SavedArtwork>> _artworks;

  @override
  void initState() {
    super.initState();
    _artworks = ArtworkGallery.load();
    ArtworkGallery.revision.addListener(_refresh);
    LocalProfiles.current.addListener(_refresh);
  }

  @override
  void dispose() {
    ArtworkGallery.revision.removeListener(_refresh);
    LocalProfiles.current.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    setState(() => _artworks = ArtworkGallery.load());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Previous artworks',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh previous artworks',
                onPressed: _refresh,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.refresh_rounded, size: 19),
              ),
            ],
          ),
          Text(
            '${LocalProfiles.current.value.name} · a little inspiration from your gallery.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<SavedArtwork>>(
              future: _artworks,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _panelMessage(
                    'Could not load saved art.',
                    action: TextButton(
                      onPressed: _refresh,
                      child: const Text('Try again'),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.data!.isEmpty) {
                  return _panelMessage(
                    'Your saved creations will show up here.',
                  );
                }

                final artworks = snapshot.data!;
                return widget.horizontal
                    ? _horizontalList(artworks)
                    : _verticalList(artworks);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalList(List<SavedArtwork> artworks) {
    return ListView.separated(
      itemCount: artworks.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final artwork = artworks[index];
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showArtwork(artwork),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                _thumbnail(artwork, width: 64, height: 58),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        artwork.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_category(artwork)} · ${_date(artwork.createdAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _horizontalList(List<SavedArtwork> artworks) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: artworks.length,
      separatorBuilder: (context, index) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final artwork = artworks[index];
        return SizedBox(
          width: 138,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _showArtwork(artwork),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _thumbnail(artwork, width: 130, height: 88)),
                  const SizedBox(height: 6),
                  Text(
                    artwork.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    '${_category(artwork)} · ${_date(artwork.createdAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _thumbnail(
    SavedArtwork artwork, {
    required double width,
    required double height,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFFFFFAF5),
        padding: const EdgeInsets.all(4),
        child: Image.memory(
          artwork.imageBytes,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.broken_image_outlined, color: AppColors.muted),
        ),
      ),
    );
  }

  Widget _panelMessage(String message, {Widget? action}) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.palette_outlined, color: AppColors.lilac, size: 28),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          ?action,
        ],
      ),
    );
  }

  void _showArtwork(SavedArtwork artwork) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 560),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        artwork.title,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    DownloadArtworkButton(artwork: artwork),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Flexible(
                  child: Image.memory(artwork.imageBytes, fit: BoxFit.contain),
                ),
                if (artwork.feedbackSummary != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    artwork.feedbackSummary!,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                const Text(
                  'Preview only. Your current studio canvas stays unchanged.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _category(SavedArtwork artwork) {
    if (artwork.title.startsWith('Mandala ')) return 'Mandala';
    if (artwork.title.startsWith('Makeup look ')) return 'Makeup';
    if (artwork.title.startsWith('Dream Room ')) return 'Dream Room';
    if (artwork.title.startsWith('Garden ')) return 'Garden';
    if (artwork.title.startsWith('Cute Pet ')) return 'Cute Pet';
    return 'Drawing';
  }

  String _date(DateTime value) {
    final date = value.toLocal();
    return '${date.day}/${date.month}/${date.year}';
  }
}
