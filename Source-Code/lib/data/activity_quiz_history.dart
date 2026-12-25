import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActivityQuizResult {
  const ActivityQuizResult({
    required this.id,
    required this.profileId,
    required this.activity,
    required this.createdAt,
    required this.answers,
  });

  final String id;
  final String profileId;
  final String activity;
  final DateTime createdAt;
  final List<String> answers;

  String get summary => answers.join(' · ');

  Map<String, Object?> toJson() => {
    'id': id,
    'profileId': profileId,
    'activity': activity,
    'createdAt': createdAt.toIso8601String(),
    'answers': answers,
  };

  factory ActivityQuizResult.fromJson(Map<String, dynamic> json) {
    return ActivityQuizResult(
      id: json['id'] as String,
      profileId: json['profileId'] as String,
      activity: json['activity'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      answers: (json['answers'] as List<dynamic>).cast<String>(),
    );
  }
}

class ActivityQuizHistory {
  static const _keyPrefix = 'hobby_hunt_activity_quizzes_';
  static final revision = ValueNotifier<int>(0);

  static Future<List<ActivityQuizResult>> load(String profileId) async {
    final preferences = await SharedPreferences.getInstance();
    final entries = preferences.getStringList(_keyFor(profileId)) ?? [];
    return entries
        .map(
          (entry) => ActivityQuizResult.fromJson(
            jsonDecode(entry) as Map<String, dynamic>,
          ),
        )
        .toList(growable: false);
  }

  static Future<void> add({
    required String profileId,
    required String activity,
    required List<String> answers,
  }) async {
    if (answers.isEmpty) {
      throw ArgumentError('At least one quiz answer is required.');
    }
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
    final result = ActivityQuizResult(
      id: id,
      profileId: profileId,
      activity: activity,
      createdAt: now,
      answers: List.unmodifiable(answers),
    );
    entries.insert(0, jsonEncode(result.toJson()));
    final didSave = await preferences.setStringList(storageKey, entries);
    if (!didSave) {
      throw StateError('The quiz result could not be saved on this device.');
    }
    revision.value++;
  }

  static String _keyFor(String profileId) => '$_keyPrefix$profileId';
}
