import 'package:material_ui/material_ui.dart';

import '../data/local_profiles.dart';
import '../data/saved_artwork.dart';
import '../theme.dart';
import '../widgets/download_artwork_button.dart';
import '../widgets/profile_menu_button.dart';

enum _GalleryFilter {
  all,
  drawing,
  mandala,
  makeup,
  dreamRoom,
  garden,
  cutePet,
}

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => GalleryScreenState();
}

class GalleryScreenState extends State<GalleryScreen> {
  late Future<List<SavedArtwork>> _artworks;
  _GalleryFilter _filter = _GalleryFilter.all;

  @override
  void initState() {
    super.initState();
    _artworks = ArtworkGallery.load();
    ArtworkGallery.revision.addListener(refresh);
    LocalProfiles.current.addListener(refresh);
  }

  @override
  void dispose() {
    ArtworkGallery.revision.removeListener(refresh);
    LocalProfiles.current.removeListener(refresh);
    super.dispose();
  }

  void refresh() {
    if (!mounted) return;
    setState(() {
      _artworks = ArtworkGallery.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My gallery',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Your drawings, mandalas, and makeup looks.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const ProfileMenuButton(),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Refresh gallery',
                onPressed: refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _GalleryFilter.values.map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: filter == _filter,
                    label: Text(_filterLabel(filter)),
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<SavedArtwork>>(
            future: _artworks,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _MessageState(
                  icon: Icons.error_outline_rounded,
                  message: 'Your gallery could not be loaded.',
                  detail: '${snapshot.error}',
                  onRetry: refresh,
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final artworks = snapshot.data!;
              if (artworks.isEmpty) {
                return const _MessageState(
                  icon: Icons.palette_outlined,
                  message: 'Your gallery is waiting for its first creation.',
                  detail: 'Tap Save in any studio to keep a new piece here.',
                );
              }
              final visibleArtworks = artworks
                  .where((artwork) => _matchesFilter(artwork, _filter))
                  .toList(growable: false);
              if (visibleArtworks.isEmpty) {
                return _MessageState(
                  icon: Icons.photo_library_outlined,
                  message:
                      'No ${_filterLabel(_filter).toLowerCase()} saved yet.',
                  detail: 'Try a studio and save your first one here.',
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 900
                      ? 3
                      : constraints.maxWidth >= 560
                      ? 2
                      : 1;
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      mainAxisExtent: 268,
                    ),
                    itemCount: visibleArtworks.length,
                    itemBuilder: (context, index) {
                      final artwork = visibleArtworks[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _showArtwork(context, artwork),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  color: Colors.white,
                                  padding: const EdgeInsets.all(10),
                                  child: Image.memory(
                                    artwork.imageBytes,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          color: AppColors.muted,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  10,
                                  14,
                                  14,
                                ),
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
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.lavender,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            _artworkCategory(artwork),
                                            style: const TextStyle(
                                              color: AppColors.lilac,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _formatDate(artwork.createdAt),
                                          style: const TextStyle(
                                            color: AppColors.muted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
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
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showArtwork(BuildContext context, SavedArtwork artwork) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 620),
          child: Padding(
            padding: const EdgeInsets.all(20),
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
                          fontSize: 18,
                        ),
                      ),
                    ),
                    DownloadArtworkButton(artwork: artwork),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
                  'Preview only. Saved artwork is never edited here.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime value) {
    final date = value.toLocal();
    return '${date.day}/${date.month}/${date.year}';
  }

  String _filterLabel(_GalleryFilter filter) {
    return switch (filter) {
      _GalleryFilter.all => 'Everything',
      _GalleryFilter.drawing => 'Drawings',
      _GalleryFilter.mandala => 'Mandalas',
      _GalleryFilter.makeup => 'Makeup',
      _GalleryFilter.dreamRoom => 'Dream rooms',
      _GalleryFilter.garden => 'Gardens',
      _GalleryFilter.cutePet => 'Cute pets',
    };
  }

  bool _matchesFilter(SavedArtwork artwork, _GalleryFilter filter) {
    return switch (filter) {
      _GalleryFilter.all => true,
      _GalleryFilter.drawing => artwork.title.startsWith('Drawing '),
      _GalleryFilter.mandala => artwork.title.startsWith('Mandala '),
      _GalleryFilter.makeup => artwork.title.startsWith('Makeup look '),
      _GalleryFilter.dreamRoom => artwork.title.startsWith('Dream Room '),
      _GalleryFilter.garden => artwork.title.startsWith('Garden '),
      _GalleryFilter.cutePet => artwork.title.startsWith('Cute Pet '),
    };
  }

  String _artworkCategory(SavedArtwork artwork) {
    if (artwork.title.startsWith('Mandala ')) return 'Mandala Art';
    if (artwork.title.startsWith('Makeup look ')) return 'Makeup';
    if (artwork.title.startsWith('Dream Room ')) return 'Dream Room';
    if (artwork.title.startsWith('Garden ')) return 'Garden';
    if (artwork.title.startsWith('Cute Pet ')) return 'Cute Pet';
    return 'Drawing';
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.message,
    required this.detail,
    this.onRetry,
  });

  final IconData icon;
  final String message;
  final String detail;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 44, color: AppColors.lilac),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 14),
                TextButton(onPressed: onRetry, child: const Text('Try again')),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
