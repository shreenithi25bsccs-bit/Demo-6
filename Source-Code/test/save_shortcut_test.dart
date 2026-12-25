import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hobby_hunt/widgets/save_shortcut.dart';

void main() {
  testWidgets('Ctrl+S invokes the active studio save action', (tester) async {
    var saveCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SaveShortcut(
          onSave: () async {
            saveCount++;
          },
          child: const Scaffold(body: Text('Studio')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS, character: 's');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(saveCount, 1);
  });
}
