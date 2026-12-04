import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bauhaus_colors.dart';

const _themeModeStorageKey = 'bauhaus_theme_mode';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden at startup');
});

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(_themeModeStorageKey);
    return switch (saved) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.light,
    };
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      _themeModeStorageKey,
      next == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      _themeModeStorageKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}

class BauhausTheme {
  static const double borderWidth = 2.5;
  static const double borderThick = 3.0;
  static const double radius = 0.0;
  static const Offset shadowOffset = Offset(4, 4);
  static const Offset shadowOffsetPressed = Offset(2, 2);

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        colors: BauhausColors.light,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        colors: BauhausColors.dark,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required BauhausColors colors,
  }) {
    final baseTextTheme = ThemeData(brightness: brightness).textTheme;
    final bodyTheme = GoogleFonts.dmSansTextTheme(baseTextTheme).apply(
      bodyColor: colors.ink,
      displayColor: colors.ink,
    );

    final displayStyle = GoogleFonts.spaceGrotesk(
      color: colors.ink,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final textTheme = bodyTheme.copyWith(
      displayLarge: displayStyle.copyWith(
        fontSize: 32,
        height: 36 / 32,
        letterSpacing: -0.64,
      ),
      headlineLarge: displayStyle.copyWith(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.28,
      ),
      headlineMedium: displayStyle.copyWith(
        fontSize: 22,
        height: 28 / 22,
      ),
      headlineSmall: displayStyle.copyWith(
        fontSize: 18,
        height: 24 / 18,
      ),
      bodyLarge: bodyTheme.bodyLarge?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: bodyTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: bodyTheme.bodySmall?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        color: colors.inkMuted,
      ),
      labelLarge: displayStyle.copyWith(
        fontSize: 14,
        height: 18 / 14,
        letterSpacing: 0.56,
      ),
      labelMedium: displayStyle.copyWith(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.60,
      ),
      labelSmall: displayStyle.copyWith(
        fontSize: 10,
        height: 14 / 10,
        letterSpacing: 0.60,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.surface,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primaryRed,
        onPrimary: colors.onPrimaryRed,
        secondary: colors.secondaryYellow,
        onSecondary: colors.onSecondaryYellow,
        tertiary: colors.tertiaryBlue,
        onTertiary: colors.onTertiaryBlue,
        error: colors.primaryRed,
        onError: colors.onPrimaryRed,
        surface: colors.surfaceCard,
        onSurface: colors.ink,
      ),
      textTheme: textTheme,
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 2,
        space: 2,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(
          bottom: BorderSide(color: colors.border, width: borderThick),
        ),
      ),
      extensions: [colors],
    );
  }
}
