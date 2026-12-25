import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/local_profiles.dart';
import 'package:hobby_hunt/screens/makeup_studio.dart';
import 'package:hobby_hunt/screens/mandala_studio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalProfiles.initialize();
  });

  testWidgets('Mandala offers flower patterns and lets users color petals', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MandalaStudioScreen()));
    await tester.pumpAndSettle();

    const designs = [
      'Lotus Bloom',
      'Daisy Garden',
      'Sunflower',
      'Cherry Blossom',
      'Rose Garden',
      'Wildflowers',
      'Leafy Bloom',
      'Star Flower',
    ];
    for (final design in designs) {
      expect(find.widgetWithText(ChoiceChip, design), findsOneWidget);
    }

    final daisyChip = find.widgetWithText(ChoiceChip, 'Daisy Garden');
    await tester.ensureVisible(daisyChip);
    await tester.tap(daisyChip);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(daisyChip).selected, isTrue);

    final patternFinder = find.byKey(const ValueKey('mandala-pattern'));
    final initialPainter = tester.widget<CustomPaint>(patternFinder).painter;
    final canvasFinder = find.byKey(const ValueKey('mandala-canvas'));
    await tester.ensureVisible(canvasFinder);
    final canvasRect = tester.getRect(canvasFinder);
    await tester.tapAt(canvasRect.center);
    await tester.pump();
    expect(
      tester.widget<CustomPaint>(patternFinder).painter,
      isNot(same(initialPainter)),
    );

    final drag = await tester.startGesture(canvasRect.center);
    await drag.moveTo(canvasRect.center.translate(36, 0));
    await drag.up();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Makeup studio provides colorful, selectable cosmetics', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MakeupStudioScreen()));
    await tester.pumpAndSettle();

    const cosmetics = [
      'Lipstick',
      'Eyeshadow',
      'Eyeliner',
      'Mascara',
      'Blush',
      'Highlighter',
      'Foundation',
    ];
    for (final cosmetic in cosmetics) {
      final chip = find.widgetWithText(ChoiceChip, cosmetic);
      await tester.ensureVisible(chip);
      expect(chip, findsOneWidget);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text('$cosmetic shades'), findsOneWidget);
    }
  });
}
