import 'package:flutter/material.dart';

/// Bauhaus Ledger color tokens extracted directly from DESIGN.md & mockups.
@immutable
class BauhausColors extends ThemeExtension<BauhausColors> {
  const BauhausColors({
    required this.surface,
    required this.surfacePaper,
    required this.surfaceCard,
    required this.surfaceContainer,
    required this.ink,
    required this.inkMuted,
    required this.primaryRed,
    required this.onPrimaryRed,
    required this.secondaryYellow,
    required this.onSecondaryYellow,
    required this.tertiaryBlue,
    required this.onTertiaryBlue,
    required this.border,
    required this.shadow,
    required this.focusHighlight,
  });

  final Color surface;
  final Color surfacePaper;
  final Color surfaceCard;
  final Color surfaceContainer;
  final Color ink;
  final Color inkMuted;
  final Color primaryRed;
  final Color onPrimaryRed;
  final Color secondaryYellow;
  final Color onSecondaryYellow;
  final Color tertiaryBlue;
  final Color onTertiaryBlue;
  final Color border;
  final Color shadow;
  final Color focusHighlight;

  static const Color red = Color(0xFFB7102A);
  static const Color redBright = Color(0xFFDB313F);
  static const Color yellow = Color(0xFFFDAB12);
  static const Color blue = Color(0xFF465B8B);
  static const Color blackInk = Color(0xFF1C1B1B);
  static const Color white = Color(0xFFFFFFFF);
  static const Color creamSurface = Color(0xFFFCF9F8);
  static const Color paperBackground = Color(0xFFF7F5EE);

  static const BauhausColors light = BauhausColors(
    surface: creamSurface,
    surfacePaper: paperBackground,
    surfaceCard: white,
    surfaceContainer: Color(0xFFF0EDEC),
    ink: blackInk,
    inkMuted: Color(0xFF5B403F),
    primaryRed: red,
    onPrimaryRed: white,
    secondaryYellow: yellow,
    onSecondaryYellow: blackInk,
    tertiaryBlue: blue,
    onTertiaryBlue: white,
    border: blackInk,
    shadow: blackInk,
    focusHighlight: Color(0xFFFFDDB3),
  );

  static const BauhausColors dark = BauhausColors(
    surface: Color(0xFF141414),
    surfacePaper: Color(0xFF101010),
    surfaceCard: Color(0xFF1E1D1D),
    surfaceContainer: Color(0xFF292727),
    ink: creamSurface,
    inkMuted: Color(0xFFCBBAB8),
    primaryRed: Color(0xFFE03448),
    onPrimaryRed: white,
    secondaryYellow: yellow,
    onSecondaryYellow: blackInk,
    tertiaryBlue: Color(0xFF667EB8),
    onTertiaryBlue: white,
    border: creamSurface,
    shadow: Color(0xFF000000),
    focusHighlight: Color(0xFF3E3016),
  );

  @override
  BauhausColors copyWith({
    Color? surface,
    Color? surfacePaper,
    Color? surfaceCard,
    Color? surfaceContainer,
    Color? ink,
    Color? inkMuted,
    Color? primaryRed,
    Color? onPrimaryRed,
    Color? secondaryYellow,
    Color? onSecondaryYellow,
    Color? tertiaryBlue,
    Color? onTertiaryBlue,
    Color? border,
    Color? shadow,
    Color? focusHighlight,
  }) {
    return BauhausColors(
      surface: surface ?? this.surface,
      surfacePaper: surfacePaper ?? this.surfacePaper,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      primaryRed: primaryRed ?? this.primaryRed,
      onPrimaryRed: onPrimaryRed ?? this.onPrimaryRed,
      secondaryYellow: secondaryYellow ?? this.secondaryYellow,
      onSecondaryYellow: onSecondaryYellow ?? this.onSecondaryYellow,
      tertiaryBlue: tertiaryBlue ?? this.tertiaryBlue,
      onTertiaryBlue: onTertiaryBlue ?? this.onTertiaryBlue,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
      focusHighlight: focusHighlight ?? this.focusHighlight,
    );
  }

  @override
  BauhausColors lerp(ThemeExtension<BauhausColors>? other, double t) {
    if (other is! BauhausColors) return this;
    return BauhausColors(
      surface: Color.lerp(surface, other.surface, t)!,
      surfacePaper: Color.lerp(surfacePaper, other.surfacePaper, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceContainer: Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      primaryRed: Color.lerp(primaryRed, other.primaryRed, t)!,
      onPrimaryRed: Color.lerp(onPrimaryRed, other.onPrimaryRed, t)!,
      secondaryYellow: Color.lerp(secondaryYellow, other.secondaryYellow, t)!,
      onSecondaryYellow: Color.lerp(onSecondaryYellow, other.onSecondaryYellow, t)!,
      tertiaryBlue: Color.lerp(tertiaryBlue, other.tertiaryBlue, t)!,
      onTertiaryBlue: Color.lerp(onTertiaryBlue, other.onTertiaryBlue, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      focusHighlight: Color.lerp(focusHighlight, other.focusHighlight, t)!,
    );
  }
}

extension BauhausColorsBuildContext on BuildContext {
  BauhausColors get bauhaus =>
      Theme.of(this).extension<BauhausColors>() ?? BauhausColors.light;
}
