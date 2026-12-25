import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local_profiles.dart';

class SavedArtwork {
  const SavedArtwork({
    required this.id,
    required this.profileId,
    required this.title,
    required this.createdAt,
    required this.pngBase64,
    this.mood,
    this.colorChoice,
    this.relaxation,
    this.enjoyment,
    this.ease,
  });

  final String id;
  final String profileId;
  final String title;
  final DateTime createdAt;
  final String pngBase64;
  final String? mood;
  final String? colorChoice;
  final String? relaxation;
  final String? enjoyment;
  final String? ease;

  Uint8List get imageBytes => base64Decode(pngBase64);

  String? get feedbackSummary {
    final details = [
      if (mood != null) 'Felt ${mood!.toLowerCase()}',
      if (colorChoice != null) 'Colors: $colorChoice',
      if (relaxation != null) 'Relaxation: $relaxation',
      if (enjoyment != null) 'Enjoyment: $enjoyment',
      if (ease != null) 'Ease: $ease',
    ];
    return details.isEmpty ? null : details.join(' · ');
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'profileId': profileId,
    'title': title,
    'createdAt': createdAt.toIso8601String(),
    'image': pngBase64,
    'mood': mood,
    'colorChoice': colorChoice,
    'relaxation': relaxation,
    'enjoyment': enjoyment,
    'ease': ease,
  };

  factory SavedArtwork.fromJson(Map<String, dynamic> json) {
    return SavedArtwork(
      id: json['id'] as String,
      profileId:
          json['profileId'] as String? ?? LocalProfiles.defaultProfile.id,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      pngBase64: json['image'] as String,
      mood: json['mood'] as String?,
      colorChoice: json['colorChoice'] as String?,
      relaxation: json['relaxation'] as String?,
      enjoyment: json['enjoyment'] as String?,
      ease: json['ease'] as String?,
    );
  }

  SavedArtwork copyWith({
    String? mood,
    String? colorChoice,
    String? relaxation,
    String? enjoyment,
    String? ease,
  }) {
    return SavedArtwork(
      id: id,
      profileId: profileId,
      title: title,
      createdAt: createdAt,
      pngBase64: pngBase64,
      mood: mood ?? this.mood,
      colorChoice: colorChoice ?? this.colorChoice,
      relaxation: relaxation ?? this.relaxation,
      enjoyment: enjoyment ?? this.enjoyment,
      ease: ease ?? this.ease,
    );
  }
}

class ArtworkGallery {
  static const _legacyStorageKey = 'hobby_hunt_saved_drawings';
  static final revision = ValueNotifier<int>(0);

  static Future<List<SavedArtwork>> load({String? profileId}) async {
    final activeProfileId = profileId ?? LocalProfiles.current.value.id;
    final preferences = await SharedPreferences.getInstance();
    final entries =
        preferences.getStringList(_storageKeyFor(activeProfileId)) ?? [];
    return entries
        .map(
          (entry) =>
              SavedArtwork.fromJson(jsonDecode(entry) as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  static Future<SavedArtwork> saveArtwork(
    Uint8List pngBytes, {
    required String titlePrefix,
  }) async {
    final profileId = LocalProfiles.current.value.id;
    final storageKey = _storageKeyFor(profileId);
    final preferences = await SharedPreferences.getInstance();
    final entries = preferences.getStringList(storageKey) ?? [];
    final now = DateTime.now();
    var id = now.microsecondsSinceEpoch.toString();
    while (entries.any((entry) {
      final json = jsonDecode(entry) as Map<String, dynamic>;
      return json['id'] == id;
    })) {
      id = (int.parse(id) + 1).toString();
    }
    final artwork = SavedArtwork(
      id: id,
      profileId: profileId,
      title: '$titlePrefix ${now.toLocal().toString().substring(0, 16)}',
      createdAt: now,
      pngBase64: base64Encode(pngBytes),
    );

    entries.insert(0, jsonEncode(artwork.toJson()));
    final didSave = await preferences.setStringList(storageKey, entries);
    if (!didSave) {
      throw StateError('The artwork could not be saved to this device.');
    }
    revision.value++;
    return artwork;
  }

  static Future<void> saveFeedback({
    required String artworkId,
    required String profileId,
    String? mood,
    String? colorChoice,
    String? relaxation,
    String? enjoyment,
    String? ease,
  }) async {
    if (mood == null &&
        colorChoice == null &&
        relaxation == null &&
        enjoyment == null &&
        ease == null) {
      throw ArgumentError(
        'At least one artwork reflection answer is required.',
      );
    }
    final preferences = await SharedPreferences.getInstance();
    final storageKey = _storageKeyFor(profileId);
    final entries = preferences.getStringList(storageKey) ?? [];
    final index = entries.indexWhere((entry) {
      final json = jsonDecode(entry) as Map<String, dynamic>;
      return json['id'] == artworkId;
    });
    if (index == -1) {
      throw StateError('The saved artwork could not be found in this profile.');
    }

    final artwork = SavedArtwork.fromJson(
      jsonDecode(entries[index]) as Map<String, dynamic>,
    );
    if (artwork.profileId != profileId) {
      throw StateError('The saved artwork belongs to a different profile.');
    }
    entries[index] = jsonEncode(
      artwork
          .copyWith(
            mood: mood,
            colorChoice: colorChoice,
            relaxation: relaxation,
            enjoyment: enjoyment,
            ease: ease,
          )
          .toJson(),
    );
    final didSave = await preferences.setStringList(storageKey, entries);
    if (!didSave) {
      throw StateError('The check-in could not be saved on this device.');
    }
    revision.value++;
  }

  static String _storageKeyFor(String profileId) {
    if (profileId == LocalProfiles.defaultProfile.id) {
      return _legacyStorageKey;
    }
    return 'hobby_hunt_saved_drawings_$profileId';
  }
}
