import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/activity_quiz_history.dart';
import 'package:hobby_hunt/data/local_profiles.dart';
import 'package:hobby_hunt/screens/quiz_hub_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalProfiles.initialize();
  });

  testWidgets('all activity quizzes and the Vibe Quiz have six questions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: QuizHubScreen(onOpenStudio: (_) {})),
    );
    await tester.pumpAndSettle();
    expect(find.text('NEW CREATOR QUIZZES'), findsOneWidget);
    expect(find.text('DRAWING, MANDALA ART & MAKEUP ARTIST'), findsOneWidget);

    Future<void> completeQuiz(
      String quizTitle,
      String activity,
      int expectedResultCount, {
      bool isVibeQuiz = false,
    }) async {
      final quizCard = find.text(quizTitle);
      await tester.ensureVisible(quizCard);
      await tester.tap(quizCard);
      await tester.pumpAndSettle();

      for (var question = 1; question <= 6; question++) {
        expect(
          find.text('Question $question of 6 · no wrong answers'),
          findsOneWidget,
        );
        final firstAnswer = find.byType(OutlinedButton).first;
        await tester.ensureVisible(firstAnswer);
        await tester.tap(firstAnswer);
        await tester.pumpAndSettle();
      }

      expect(
        find.text(isVibeQuiz ? 'Your hobby match' : 'Your quiz is complete!'),
        findsOneWidget,
      );
      final results = await ActivityQuizHistory.load(
        LocalProfiles.current.value.id,
      );
      expect(results, hasLength(expectedResultCount));
      expect(results.first.activity, activity);
      expect(results.first.answers, hasLength(6));

      await tester.tap(find.text('All quizzes'));
      await tester.pumpAndSettle();
    }

    const activities = [
      ('Drawing Quiz', 'Drawing'),
      ('Mandala Art Quiz', 'Mandala Art'),
      ('Makeup Artist Quiz', 'Makeup Artist'),
      ('Dream Room Designer Quiz', 'Dream Room Designer'),
      ('Garden Creator Quiz', 'Garden Creator'),
      ('Cute Pet Creator Quiz', 'Cute Pet Creator'),
    ];
    for (var index = 0; index < activities.length; index++) {
      final (title, activity) = activities[index];
      await completeQuiz(title, activity, index + 1);
    }
    await completeQuiz('Vibe Quiz', 'Vibe Quiz', 7, isVibeQuiz: true);
  });
}
