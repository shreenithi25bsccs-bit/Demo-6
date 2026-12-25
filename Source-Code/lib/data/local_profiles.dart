import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalProfile {
  const LocalProfile({
    required this.id,
    required this.name,
    required this.avatarColorIndex,
  });

  final String id;
  final String name;
  final int avatarColorIndex;

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'avatarColorIndex': avatarColorIndex,
  };

  factory LocalProfile.fromJson(Map<String, dynamic> json) {
    return LocalProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      avatarColorIndex: json['avatarColorIndex'] as int,
    );
  }
}

class LocalProfiles {
  static const _profilesKey = 'hobby_hunt_local_profiles';
  static const _activeProfileKey = 'hobby_hunt_active_profile';
  static const defaultProfile = LocalProfile(
    id: 'default',
    name: 'My profile',
    avatarColorIndex: 0,
  );

  static final ValueNotifier<LocalProfile> current = ValueNotifier(
    defaultProfile,
  );
  static List<LocalProfile> _profiles = [defaultProfile];

  static List<LocalProfile> get profiles => List.unmodifiable(_profiles);

  static Future<void> initialize() async {
    final preferences = await SharedPreferences.getInstance();
    final savedProfiles = preferences.getStringList(_profilesKey) ?? [];
    final profiles = savedProfiles
        .map(
          (entry) =>
              LocalProfile.fromJson(jsonDecode(entry) as Map<String, dynamic>),
        )
        .toList();

    if (profiles.every((profile) => profile.id != defaultProfile.id)) {
      profiles.insert(0, defaultProfile);
    }
    if (profiles.isEmpty) profiles.add(defaultProfile);

    if (savedProfiles.isEmpty || profiles.length != savedProfiles.length) {
      final didSave = await preferences.setStringList(
        _profilesKey,
        profiles.map((profile) => jsonEncode(profile.toJson())).toList(),
      );
      if (!didSave) {
        throw StateError('Local profiles could not be initialized.');
      }
    }

    _profiles = profiles;
    final activeId = preferences.getString(_activeProfileKey);
    final activeProfile = _profiles.firstWhere(
      (profile) => profile.id == activeId,
      orElse: () => defaultProfile,
    );
    current.value = activeProfile;
    if (activeProfile.id != activeId) {
      final didSave = await preferences.setString(
        _activeProfileKey,
        activeProfile.id,
      );
      if (!didSave) {
        throw StateError('The active profile could not be saved.');
      }
    }
  }

  static Future<LocalProfile> create(String name) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'A profile name is required.');
    }

    final preferences = await SharedPreferences.getInstance();
    var id = 'profile-${DateTime.now().microsecondsSinceEpoch}';
    while (_profiles.any((profile) => profile.id == id)) {
      id = '$id-1';
    }
    final profile = LocalProfile(
      id: id,
      name: cleanName,
      avatarColorIndex: _profiles.length,
    );
    final profiles = [..._profiles, profile];
    final didSaveProfiles = await preferences.setStringList(
      _profilesKey,
      profiles.map((entry) => jsonEncode(entry.toJson())).toList(),
    );
    if (!didSaveProfiles) {
      throw StateError('The new profile could not be saved.');
    }

    final didSaveActiveProfile = await preferences.setString(
      _activeProfileKey,
      profile.id,
    );
    if (!didSaveActiveProfile) {
      throw StateError(
        'The new profile was created but could not be selected.',
      );
    }
    _profiles = profiles;
    current.value = profile;
    return profile;
  }

  static Future<void> activate(String profileId) async {
    final profile = _profiles.firstWhere(
      (entry) => entry.id == profileId,
      orElse: () => throw ArgumentError.value(
        profileId,
        'profileId',
        'The selected profile does not exist.',
      ),
    );
    final preferences = await SharedPreferences.getInstance();
    final didSave = await preferences.setString(_activeProfileKey, profile.id);
    if (!didSave) {
      throw StateError('The selected profile could not be saved.');
    }
    current.value = profile;
  }

  static Future<LocalProfile> activateGuest() async {
    for (final profile in _profiles) {
      if (profile.name.toLowerCase() == 'guest') {
        await activate(profile.id);
        return profile;
      }
    }
    return create('Guest');
  }
}
