import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class SaveArtworkIntent extends Intent {
  const SaveArtworkIntent();
}

class SaveShortcut extends StatelessWidget {
  const SaveShortcut({required this.onSave, required this.child, super.key});

  final Future<void> Function() onSave;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.keyS, control: true):
            SaveArtworkIntent(),
      },
      child: Actions(
        actions: {
          SaveArtworkIntent: CallbackAction<SaveArtworkIntent>(
            onInvoke: (_) {
              unawaited(onSave());
              return null;
            },
          ),
        },
        child: Focus(autofocus: true, child: child),
      ),
    );
  }
}
