import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/activity_mood_log.dart';
import 'package:hobby_hunt/data/local_profiles.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalProfiles.initialize();
  });

  test('stores before and after moods separately for each profile', () async {
    final firstProfile = LocalProfiles.current.value;
    await ActivityMoodHistory.add(
      profileId: firstProfile.id,
      activity: 'Drawing',
      beforeMood: 'Bored',
      afterMood: 'Calm',
    );

    final secondProfile = await LocalProfiles.create('Alex');
    expect(await ActivityMoodHistory.load(secondProfile.id), isEmpty);
    await ActivityMoodHistory.add(
      profileId: secondProfile.id,
      activity: 'Mandala Art',
      beforeMood: 'Normal',
      afterMood: 'Happy',
    );

    final firstHistory = await ActivityMoodHistory.load(firstProfile.id);
    final secondHistory = await ActivityMoodHistory.load(secondProfile.id);
    expect(firstHistory.single.beforeMood, 'Bored');
    expect(firstHistory.single.afterMood, 'Calm');
    expect(secondHistory.single.beforeMood, 'Normal');
    expect(secondHistory.single.afterMood, 'Happy');
  });

  test(
    'completed activities are recorded when mood check-ins are skipped',
    () async {
      await ActivityMoodHistory.add(
        profileId: LocalProfiles.current.value.id,
        activity: 'Makeup Artist',
        beforeMood: null,
        afterMood: null,
      );

      final history = await ActivityMoodHistory.load(
        LocalProfiles.current.value.id,
      );
      expect(history, hasLength(1));
      expect(history.single.beforeMood, isNull);
      expect(history.single.afterMood, isNull);
    },
  );
}
