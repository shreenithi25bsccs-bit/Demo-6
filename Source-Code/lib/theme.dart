import 'package:material_ui/material_ui.dart';

class AppColors {
  static const ink = Color(0xFF302E3A);
  static const muted = Color(0xFF777483);
  static const canvas = Color(0xFFFFFAF5);
  static const lavender = Color(0xFFEDE6FF);
  static const lilac = Color(0xFF8066C8);
  static const peach = Color(0xFFFFE5D8);
  static const mint = Color(0xFFDDF3E9);
  static const yellow = Color(0xFFFFF0C7);
  static const border = Color(0xFFECE7E1);

  static const palette = [
    Color(0xFF352E46),
    Color(0xFF8066C8),
    Color(0xFFB9A0F5),
    Color(0xFFEE7695),
    Color(0xFFEF8D68),
    Color(0xFFFFC66E),
    Color(0xFF73B9A2),
    Color(0xFF5E9BD7),
    Color(0xFF75C9D0),
    Color(0xFFAF7655),
    Color(0xFFCBD3DA),
    Color(0xFFFFFFFF),
  ];
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.lilac,
      brightness: Brightness.light,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.canvas,
        indicatorColor: AppColors.peach,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected)
                ? AppColors.lilac
                : AppColors.muted,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          );
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.lilac,
        thumbColor: AppColors.lilac,
        inactiveTrackColor: AppColors.lavender,
        overlayColor: AppColors.lilac.withValues(alpha: 0.12),
      ),
    );
  }
}
