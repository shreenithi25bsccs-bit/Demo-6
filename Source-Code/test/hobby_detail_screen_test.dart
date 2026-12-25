import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/local_profiles.dart';
import 'package:hobby_hunt/screens/home_screen.dart';
import 'package:hobby_hunt/screens/hobby_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalProfiles.initialize();
  });

  testWidgets('challenge completion persists when reopening hobby details', (
    tester,
  ) async {
    Future<void> openDetails() async {
      await tester.pumpWidget(
        MaterialApp(
          home: HobbyDetailScreen(kind: HobbyKind.garden, onStart: () {}),
        ),
      );
      await tester.pumpAndSettle();
    }

    await openDetails();
    expect(find.text('0 / 7 days'), findsOneWidget);

    final firstDay = find.byType(CheckboxListTile).at(4);
    await tester.ensureVisible(firstDay);
    await tester.tap(firstDay);
    await tester.pumpAndSettle();
    expect(find.text('1 / 7 days'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await openDetails();
    expect(find.text('1 / 7 days'), findsOneWidget);
  });
}
