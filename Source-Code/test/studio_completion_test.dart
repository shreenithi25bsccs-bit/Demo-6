import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/local_profiles.dart';
import 'package:hobby_hunt/data/saved_artwork.dart';
import 'package:hobby_hunt/screens/drawing_studio.dart';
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

  testWidgets('Ctrl+S saves a drawing, records its quiz, and keeps older art', (
    tester,
  ) async {
    final older = await ArtworkGallery.saveArtwork(
      Uint8List.fromList([1]),
      titlePrefix: 'Drawing',
    );
    await tester.pumpWidget(const MaterialApp(home: DrawingStudioScreen()));
    await tester.pumpAndSettle();

    final canvasRect = tester.getRect(find.byType(RepaintBoundary).first);
    final stroke = await tester.startGesture(
      canvasRect.center,
      kind: PointerDeviceKind.mouse,
    );
    await stroke.moveTo(canvasRect.center.translate(35, 28));
    await stroke.up();
    await tester.pump();

    await _pressCtrlS(tester);
    await tester.pumpAndSettle();
    expect(find.text('A tiny drawing check-in'), findsOneWidget);

    await tester.tap(find.text('Calm'));
    await tester.tap(find.text('Yes'));
    await tester.tap(find.text('Save check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Activity completed!'), findsOneWidget);

    await tester.tap(find.text('Keep creating'));
    await tester.pumpAndSettle();
    final saved = await ArtworkGallery.load();
    expect(saved, hasLength(2));
    expect(saved.any((artwork) => artwork.id == older.id), isTrue);
    expect(saved.first.mood, 'Calm');
    expect(saved.first.enjoyment, 'Yes');
  });

  testWidgets('Mandala Save completes its color and relaxation quiz', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MandalaStudioScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(CustomPaint).first);
    await tester.pump();
    await tester.tap(find.text('Save').first);
    await tester.pumpAndSettle();
    expect(find.text('Mandala check-in'), findsOneWidget);

    await tester.tap(find.text('Warm'));
    await tester.tap(find.text('Very relaxed'));
    await tester.tap(find.text('A lot'));
    await tester.tap(find.text('Save check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Activity completed!'), findsOneWidget);

    await tester.tap(find.text('Keep creating'));
    await tester.pumpAndSettle();
    final saved = await ArtworkGallery.load();
    expect(saved, hasLength(1));
    expect(saved.single.colorChoice, 'Warm');
    expect(saved.single.relaxation, 'Very relaxed');
    expect(saved.single.enjoyment, 'A lot');
  });

  testWidgets('Makeup Save completes its enjoyment and ease quiz', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MakeupStudioScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Blush'));
    await tester.tap(find.text('Save').first);
    await tester.pumpAndSettle();
    expect(find.text('A quick makeup check-in'), findsOneWidget);

    await tester.tap(find.text('It was fun'));
    await tester.tap(find.text('Easy'));
    await tester.tap(find.text('Save check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Activity completed!'), findsOneWidget);

    await tester.tap(find.text('Keep creating'));
    await tester.pumpAndSettle();
    final saved = await ArtworkGallery.load();
    expect(saved, hasLength(1));
    expect(saved.single.enjoyment, 'It was fun');
    expect(saved.single.ease, 'Easy');
  });
}

Future<void> _pressCtrlS(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS, character: 's');
  await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
}
