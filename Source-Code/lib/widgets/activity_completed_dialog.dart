import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class ActivityCompletedDialog {
  static Future<void> show(BuildContext context, {required String activity}) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.celebration_outlined,
          color: AppColors.lilac,
          size: 34,
        ),
        title: const Text('Activity completed!'),
        content: Text(
          '$activity is safely saved in My gallery. Nice work showing up for yourself.',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Keep creating'),
          ),
        ],
      ),
    );
  }
}
