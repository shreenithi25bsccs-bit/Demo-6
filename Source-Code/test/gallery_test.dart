import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/local_profiles.dart';
import 'package:hobby_hunt/data/saved_artwork.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalProfiles.initialize();
  });

  test(
    'adds each saved artwork without replacing earlier gallery items',
    () async {
      final first = await ArtworkGallery.saveArtwork(
        Uint8List.fromList([1, 2, 3]),
        titlePrefix: 'Drawing',
      );
      final second = await ArtworkGallery.saveArtwork(
        Uint8List.fromList([4, 5, 6]),
        titlePrefix: 'Mandala',
      );

      final gallery = await ArtworkGallery.load();
      expect(gallery, hasLength(2));
      expect(gallery.first.id, second.id);
      expect(gallery.last.id, first.id);
      expect(gallery.first.title, startsWith('Mandala '));
      expect(gallery.last.title, startsWith('Drawing '));
      expect(gallery.last.imageBytes, [1, 2, 3]);
    },
  );

  test('each local profile has an independent gallery', () async {
    final defaultProfile = LocalProfiles.current.value;
    await ArtworkGallery.saveArtwork(
      Uint8List.fromList([1]),
      titlePrefix: 'Drawing',
    );

    final secondProfile = await LocalProfiles.create('Alex');
    expect(await ArtworkGallery.load(), isEmpty);
    await ArtworkGallery.saveArtwork(
      Uint8List.fromList([2]),
      titlePrefix: 'Makeup look',
    );

    await LocalProfiles.activate(defaultProfile.id);
    final defaultGallery = await ArtworkGallery.load();
    expect(defaultGallery, hasLength(1));
    expect(defaultGallery.single.title, startsWith('Drawing '));

    await LocalProfiles.activate(secondProfile.id);
    final secondGallery = await ArtworkGallery.load();
    expect(secondGallery, hasLength(1));
    expect(secondGallery.single.title, startsWith('Makeup look '));
  });

  test(
    'saved artworks and active profile survive app reinitialization',
    () async {
      final profile = await LocalProfiles.create('Guest');
      await ArtworkGallery.saveArtwork(
        Uint8List.fromList([1, 2]),
        titlePrefix: 'Drawing',
      );
      await ArtworkGallery.saveArtwork(
        Uint8List.fromList([3, 4]),
        titlePrefix: 'Mandala Lotus',
      );

      await LocalProfiles.initialize();

      expect(LocalProfiles.current.value.id, profile.id);
      final gallery = await ArtworkGallery.load();
      expect(gallery, hasLength(2));
      expect(gallery.first.title, startsWith('Mandala Lotus '));
      expect(gallery.last.title, startsWith('Drawing '));
    },
  );

  test('drawing check-in stays attached to its artwork only', () async {
    final older = await ArtworkGallery.saveArtwork(
      Uint8List.fromList([1]),
      titlePrefix: 'Drawing',
    );
    final current = await ArtworkGallery.saveArtwork(
      Uint8List.fromList([2]),
      titlePrefix: 'Drawing',
    );

    await ArtworkGallery.saveFeedback(
      artworkId: current.id,
      profileId: current.profileId,
      mood: 'Calm',
      enjoyment: 'Yes',
    );

    final gallery = await ArtworkGallery.load();
    final savedCurrent = gallery.firstWhere(
      (artwork) => artwork.id == current.id,
    );
    final savedOlder = gallery.firstWhere((artwork) => artwork.id == older.id);
    expect(savedCurrent.mood, 'Calm');
    expect(savedCurrent.enjoyment, 'Yes');
    expect(savedOlder.mood, isNull);
    expect(savedOlder.enjoyment, isNull);
  });

  test(
    'mandala reflection saves colors and relaxation on that mandala',
    () async {
      final mandala = await ArtworkGallery.saveArtwork(
        Uint8List.fromList([3]),
        titlePrefix: 'Mandala',
      );
      await ArtworkGallery.saveFeedback(
        artworkId: mandala.id,
        profileId: mandala.profileId,
        colorChoice: 'Warm',
        relaxation: 'Very relaxed',
        enjoyment: 'A lot',
      );

      final saved = (await ArtworkGallery.load()).single;
      expect(saved.colorChoice, 'Warm');
      expect(saved.relaxation, 'Very relaxed');
      expect(saved.enjoyment, 'A lot');
    },
  );

  test('makeup check-in is stored with the saved look', () async {
    final makeup = await ArtworkGallery.saveArtwork(
      Uint8List.fromList([4]),
      titlePrefix: 'Makeup look',
    );
    await ArtworkGallery.saveFeedback(
      artworkId: makeup.id,
      profileId: makeup.profileId,
      enjoyment: 'Loved it',
      ease: 'Easy',
    );

    final saved = (await ArtworkGallery.load()).single;
    expect(saved.enjoyment, 'Loved it');
    expect(saved.ease, 'Easy');
  });
}
