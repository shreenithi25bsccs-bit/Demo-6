import 'package:material_ui/material_ui.dart';

import 'data/activity_mood_log.dart';
import 'data/local_profiles.dart';
import 'screens/drawing_studio.dart';
import 'screens/gallery_screen.dart';
import 'screens/hobby_detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/quiz_hub_screen.dart';
import 'screens/creator_studio.dart';
import 'screens/makeup_studio.dart';
import 'screens/mandala_studio.dart';
import 'screens/progress_screen.dart';
import 'theme.dart';
import 'widgets/mood_check_in_dialog.dart';

void main() {
  runApp(const HobbyHuntApp());
}

class HobbyHuntApp extends StatefulWidget {
  const HobbyHuntApp({super.key});

  @override
  State<HobbyHuntApp> createState() => _HobbyHuntAppState();
}

class _HobbyHuntAppState extends State<HobbyHuntApp> {
  late Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = LocalProfiles.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HobbyHunt',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: FutureBuilder<void>(
        future: _initialization,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'HobbyHunt could not load local profiles.',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text('${snapshot.error}', textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _initialization = LocalProfiles.initialize();
                          });
                        },
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return const HomeShell();
        },
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final _galleryKey = GlobalKey<GalleryScreenState>();
  final _journalKey = GlobalKey<JournalScreenState>();
  final _progressKey = GlobalKey<ProgressScreenState>();

  Future<void> _openStudio(HobbyKind hobby) async {
    final activity = switch (hobby) {
      HobbyKind.drawing => 'Drawing',
      HobbyKind.mandala => 'Mandala Art',
      HobbyKind.makeup => 'Makeup Artist',
      HobbyKind.dreamRoom => 'Dream Room Designer',
      HobbyKind.garden => 'Garden Creator',
      HobbyKind.cutePet => 'Cute Pet Creator',
    };
    final profileId = LocalProfiles.current.value.id;
    final beforeMood = await MoodCheckInDialog.show(
      context,
      activity: activity,
      isAfter: false,
    );
    if (!mounted) return;

    final Widget page = switch (hobby) {
      HobbyKind.drawing => const DrawingStudioScreen(),
      HobbyKind.mandala => const MandalaStudioScreen(),
      HobbyKind.makeup => const MakeupStudioScreen(),
      HobbyKind.dreamRoom ||
      HobbyKind.garden ||
      HobbyKind.cutePet => CreatorStudioScreen(kind: hobby),
    };
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    if (!mounted) return;

    final afterMood = await MoodCheckInDialog.show(
      context,
      activity: activity,
      isAfter: true,
    );
    if (!mounted) return;
    try {
      await ActivityMoodHistory.add(
        profileId: profileId,
        activity: activity,
        beforeMood: beforeMood,
        afterMood: afterMood,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save mood check-in: $error')),
      );
    }
  }

  Future<void> _openHobby(HobbyKind hobby) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            HobbyDetailScreen(kind: hobby, onStart: () => _openStudio(hobby)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            HomeScreen(
              onOpenStudio: _openHobby,
              onOpenQuiz: () => setState(() => _selectedIndex = 4),
            ),
            HobbiesScreen(onOpenStudio: _openHobby),
            GalleryScreen(key: _galleryKey),
            JournalScreen(key: _journalKey),
            QuizHubScreen(onOpenStudio: _openStudio),
            ProgressScreen(key: _progressKey),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
          if (index == 2) {
            _galleryKey.currentState?.refresh();
          } else if (index == 3) {
            _journalKey.currentState?.refresh();
          } else if (index == 5) {
            _progressKey.currentState?.refresh();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.palette_outlined),
            selectedIcon: Icon(Icons.palette_rounded),
            label: 'Hobbies',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_outlined),
            selectedIcon: Icon(Icons.collections),
            label: 'Gallery',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz_rounded),
            label: 'Quiz',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
