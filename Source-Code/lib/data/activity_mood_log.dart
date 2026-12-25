import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActivityMoodLog {
  const ActivityMoodLog({
    required this.id,
    required this.profileId,
    required this.activity,
    required this.createdAt,
    this.beforeMood,
    this.afterMood,
  });

  final String id;
  final String profileId;
  final String activity;
  final DateTime createdAt;
  final String? beforeMood;
  final String? afterMood;

  Map<String, Object?> toJson() => {
    'id': id,
    'profileId': profileId,
    'activity': activity,
    'createdAt': createdAt.toIso8601String(),
    'beforeMood': beforeMood,
    'afterMood': afterMood,
  };

  factory ActivityMoodLog.fromJson(Map<String, dynamic> json) {
    return ActivityMoodLog(
      id: json['id'] as String,
      profileId: json['profileId'] as String,
      activity: json['activity'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      beforeMood: json['beforeMood'] as String?,
      afterMood: json['afterMood'] as String?,
    );
  }
}

class ActivityMoodHistory {
  static const _keyPrefix = 'hobby_hunt_activity_moods_';
  static final revision = ValueNotifier<int>(0);

  static Future<List<ActivityMoodLog>> load(String profileId) async {
    final preferences = await SharedPreferences.getInstance();
    final entries = preferences.getStringList(_keyFor(profileId)) ?? [];
    return entries
        .map(
          (entry) => ActivityMoodLog.fromJson(
            jsonDecode(entry) as Map<String, dynamic>,
          ),
        )
        .toList(growable: false);
  }

  static Future<void> add({
    required String profileId,
    required String activity,
    required String? beforeMood,
    required String? afterMood,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final storageKey = _keyFor(profileId);
    final entries = preferences.getStringList(storageKey) ?? [];
    final now = DateTime.now();
    var id = now.microsecondsSinceEpoch.toString();
    while (entries.any((entry) {
      final json = jsonDecode(entry) as Map<String, dynamic>;
      return json['id'] == id;
    })) {
      id = (int.parse(id) + 1).toString();
    }
    final log = ActivityMoodLog(
      id: id,
      profileId: profileId,
      activity: activity,
      createdAt: now,
      beforeMood: beforeMood,
      afterMood: afterMood,
    );

    entries.insert(0, jsonEncode(log.toJson()));
    final didSave = await preferences.setStringList(storageKey, entries);
    if (!didSave) {
      throw StateError('The mood check-in could not be saved on this device.');
    }
    revision.value++;
  }

  static String _keyFor(String profileId) => '$_keyPrefix$profileId';
}
