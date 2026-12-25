class MakeupTheme {
  const MakeupTheme({
    required this.name,
    required this.prompt,
    required this.lipstick,
    required this.eyeshadow,
    required this.blush,
  });

  final String name;
  final String prompt;
  final int lipstick;
  final int eyeshadow;
  final int blush;
}

class DailyCreativeChallenge {
  const DailyCreativeChallenge({
    required this.mandalaIndex,
    required this.mandalaPrompt,
    required this.makeupThemeIndex,
  });

  static const mandalaNames = [
    'Lotus Bloom',
    'Daisy Garden',
    'Sunflower',
    'Cherry Blossom',
    'Rose Garden',
    'Wildflowers',
    'Leafy Bloom',
    'Star Flower',
  ];
  static const mandalaPrompts = [
    'Color the lotus petals in soft shades that help you unwind.',
    'Give the daisy garden a few bright, cheerful colors.',
    'Add sunny colors to the sunflower petals and center.',
    'Try gentle pinks and purples in the cherry blossoms.',
    'Choose a calming palette for your rose garden.',
    'Mix colors freely across the wildflower petals.',
    'Bring the leafy bloom to life with greens and favorite colors.',
    'Fill the star flower with any colors you enjoy.',
  ];

  static const makeupThemes = [
    MakeupTheme(
      name: 'Sunset glow',
      prompt: 'Try a warm shade with one surprising pop of color.',
      lipstick: 0xFFC93765,
      eyeshadow: 0xFFFFC66E,
      blush: 0xFFEF8D68,
    ),
    MakeupTheme(
      name: 'Lavender dream',
      prompt: 'Mix soft purples and rosy shades for a playful look.',
      lipstick: 0xFF9A4E91,
      eyeshadow: 0xFFB9A0F5,
      blush: 0xFFEA9DAF,
    ),
    MakeupTheme(
      name: 'Ocean shimmer',
      prompt: 'Explore cool blues and teals on your face template.',
      lipstick: 0xFF5E7FB0,
      eyeshadow: 0xFF75C9D0,
      blush: 0xFF9BC3E0,
    ),
    MakeupTheme(
      name: 'Garden party',
      prompt: 'Pair a leafy green with any shade that makes you smile.',
      lipstick: 0xFF63917B,
      eyeshadow: 0xFFB9C987,
      blush: 0xFFE76F8A,
    ),
    MakeupTheme(
      name: 'Berry pop',
      prompt: 'Build a bold berry look, or soften it with a pastel.',
      lipstick: 0xFF8E3F71,
      eyeshadow: 0xFFC8A4D8,
      blush: 0xFFEE7695,
    ),
  ];

  final int mandalaIndex;
  final String mandalaPrompt;
  final int makeupThemeIndex;

  MakeupTheme get makeupTheme => makeupThemes[makeupThemeIndex];

  static DailyCreativeChallenge forDate(DateTime date) {
    final dayIndex = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(2024, 1, 1)).inDays;
    final mandalaIndex = _positiveModulo(dayIndex, mandalaNames.length);
    return DailyCreativeChallenge(
      mandalaIndex: mandalaIndex,
      mandalaPrompt: mandalaPrompts[mandalaIndex],
      makeupThemeIndex: _positiveModulo(dayIndex, makeupThemes.length),
    );
  }

  static int _positiveModulo(int value, int divisor) {
    return (value % divisor + divisor) % divisor;
  }
}
