import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/local_profiles.dart';
import 'package:hobby_hunt/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalProfiles.initialize();
  });

  testWidgets('switching refreshable tabs does not throw setState errors', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeShell()));
    await tester.pumpAndSettle();

    for (final tab in ['Gallery', 'Journal', 'Progress']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$tab tab refresh');
    }
  });
}
