import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/local_profiles.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalProfiles.initialize();
  });

  test('reuses the Guest profile instead of creating duplicates', () async {
    final firstGuest = await LocalProfiles.activateGuest();
    await LocalProfiles.activate(LocalProfiles.defaultProfile.id);
    final secondGuest = await LocalProfiles.activateGuest();

    expect(secondGuest.id, firstGuest.id);
    expect(
      LocalProfiles.profiles.where(
        (profile) => profile.name.toLowerCase() == 'guest',
      ),
      hasLength(1),
    );
    expect(LocalProfiles.current.value.id, firstGuest.id);
  });
}
