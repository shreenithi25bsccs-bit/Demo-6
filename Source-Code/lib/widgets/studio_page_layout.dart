import 'package:material_ui/material_ui.dart';

import 'previous_artworks_panel.dart';

class StudioPageLayout extends StatelessWidget {
  const StudioPageLayout({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1180) {
          return Row(
            children: [
              Expanded(child: child),
              const SizedBox(width: 16),
              SizedBox(
                width: 286,
                child: PreviousArtworksPanel(horizontal: false),
              ),
              const SizedBox(width: 16),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: child),
            SizedBox(
              height: 190,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: PreviousArtworksPanel(horizontal: true),
              ),
            ),
          ],
        );
      },
    );
  }
}
