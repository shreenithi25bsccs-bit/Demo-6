import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/daily_challenge.dart';

void main() {
  test(
    'daily mandala and makeup designs remain stable for a date and rotate',
    () {
      final firstDay = DailyCreativeChallenge.forDate(DateTime(2026, 12, 24));
      final sameDay = DailyCreativeChallenge.forDate(
        DateTime(2026, 12, 24, 23, 59),
      );
      final nextDay = DailyCreativeChallenge.forDate(DateTime(2026, 12, 25));

      expect(sameDay.mandalaIndex, firstDay.mandalaIndex);
      expect(sameDay.makeupThemeIndex, firstDay.makeupThemeIndex);
      expect(nextDay.mandalaIndex, isNot(firstDay.mandalaIndex));
      expect(nextDay.makeupThemeIndex, isNot(firstDay.makeupThemeIndex));
    },
  );
}
