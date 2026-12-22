import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'constants.dart';

/// iOS-inspired palette for Closette so widgets never hardcode hex values.
@immutable
class ClosetteColors extends ThemeExtension<ClosetteColors> {
  const ClosetteColors({
    required this.creamBackground,
    required this.cardCream,
    required this.powderBlue,
    required this.deepBlue,
    required this.cherryRed,
    required this.softBrown,
    required this.softBrownMuted,
    required this.warmShadow,
    required this.blushTint,
    required this.butterTint,
    required this.sageTint,
    required this.inkBlack,
    required this.cobaltBlue,
    required this.mintGreen,
    required this.hairline,
  });

  /// Crisp white app background.
  final Color creamBackground;

  /// Soft iOS grouped card surface (#F4F5F7).
  final Color cardCream;

  /// Soft sky blue accent card (#8DBFE8).
  final Color powderBlue;

  /// Deep cobalt/slate blue for accents (#2F5BEA).
  final Color deepBlue;

  /// Crisp coral/crimson for hearts & destructive actions (#EF4444).
  final Color cherryRed;

  /// Primary ink text color (#141416).
  final Color softBrown;

  /// Muted iOS secondary label (#767A82).
  final Color softBrownMuted;

  /// Soft ambient shadow.
  final Color warmShadow;

  /// Soft peach/blush tint (#FCE7E3).
  final Color blushTint;

  /// Soft butter/warm tint (#FEF3C7).
  final Color butterTint;

  /// Soft mint tint (#DCFCE7).
  final Color sageTint;

  /// High-contrast iOS pill CTA black (#141416).
  final Color inkBlack;

  /// Vivid iOS widget cobalt blue (#3E6FF4).
  final Color cobaltBlue;

  /// Playful mint green (#6CE08A).
  final Color mintGreen;

  /// Subtle hairline divider (#E5E7EB).
  final Color hairline;

  static const ClosetteColors light = ClosetteColors(
    creamBackground: Color(0xFFFFFFFF),
    cardCream: Color(0xFFF4F5F7),
    powderBlue: Color(0xFF9AC5EB),
    deepBlue: Color(0xFF2F5BEA),
    cherryRed: Color(0xFFEF4444),
    softBrown: Color(0xFF141416),
    softBrownMuted: Color(0xFF767A82),
    warmShadow: Color(0x14000000),
    blushTint: Color(0xFFFCE7E3),
    butterTint: Color(0xFFFEF3C7),
    sageTint: Color(0xFFDCFCE7),
    inkBlack: Color(0xFF141416),
    cobaltBlue: Color(0xFF3E6FF4),
    mintGreen: Color(0xFF6CE08A),
    hairline: Color(0xFFE5E7EB),
  );

  @override
  ClosetteColors copyWith({
    Color? creamBackground,
    Color? cardCream,
    Color? powderBlue,
    Color? deepBlue,
    Color? cherryRed,
    Color? softBrown,
    Color? softBrownMuted,
    Color? warmShadow,
    Color? blushTint,
    Color? butterTint,
    Color? sageTint,
    Color? inkBlack,
    Color? cobaltBlue,
    Color? mintGreen,
    Color? hairline,
  }) {
    return ClosetteColors(
      creamBackground: creamBackground ?? this.creamBackground,
      cardCream: cardCream ?? this.cardCream,
      powderBlue: powderBlue ?? this.powderBlue,
      deepBlue: deepBlue ?? this.deepBlue,
      cherryRed: cherryRed ?? this.cherryRed,
      softBrown: softBrown ?? this.softBrown,
      softBrownMuted: softBrownMuted ?? this.softBrownMuted,
      warmShadow: warmShadow ?? this.warmShadow,
      blushTint: blushTint ?? this.blushTint,
      butterTint: butterTint ?? this.butterTint,
      sageTint: sageTint ?? this.sageTint,
      inkBlack: inkBlack ?? this.inkBlack,
      cobaltBlue: cobaltBlue ?? this.cobaltBlue,
      mintGreen: mintGreen ?? this.mintGreen,
      hairline: hairline ?? this.hairline,
    );
  }

  @override
  ClosetteColors lerp(ThemeExtension<ClosetteColors>? other, double t) {
    if (other is! ClosetteColors) return this;
    return ClosetteColors(
      creamBackground: Color.lerp(creamBackground, other.creamBackground, t)!,
      cardCream: Color.lerp(cardCream, other.cardCream, t)!,
      powderBlue: Color.lerp(powderBlue, other.powderBlue, t)!,
      deepBlue: Color.lerp(deepBlue, other.deepBlue, t)!,
      cherryRed: Color.lerp(cherryRed, other.cherryRed, t)!,
      softBrown: Color.lerp(softBrown, other.softBrown, t)!,
      softBrownMuted: Color.lerp(softBrownMuted, other.softBrownMuted, t)!,
      warmShadow: Color.lerp(warmShadow, other.warmShadow, t)!,
      blushTint: Color.lerp(blushTint, other.blushTint, t)!,
      butterTint: Color.lerp(butterTint, other.butterTint, t)!,
      sageTint: Color.lerp(sageTint, other.sageTint, t)!,
      inkBlack: Color.lerp(inkBlack, other.inkBlack, t)!,
      cobaltBlue: Color.lerp(cobaltBlue, other.cobaltBlue, t)!,
      mintGreen: Color.lerp(mintGreen, other.mintGreen, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
    );
  }
}

extension ClosetteThemeX on BuildContext {
  ClosetteColors get closetteColors =>
      Theme.of(this).extension<ClosetteColors>() ?? ClosetteColors.light;

  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
}

abstract final class ClosetteTheme {
  static TextStyle eyebrowStyle(
    BuildContext context, {
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
  }) {
    final colors = context.closetteColors;
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? colors.softBrownMuted,
    );
  }

  static ThemeData light() {
    const palette = ClosetteColors.light;

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: palette.inkBlack,
      onPrimary: palette.creamBackground,
      primaryContainer: palette.cardCream,
      onPrimaryContainer: palette.inkBlack,
      secondary: palette.cobaltBlue,
      onSecondary: palette.creamBackground,
      secondaryContainer: palette.powderBlue.withValues(alpha: 0.3),
      onSecondaryContainer: palette.inkBlack,
      tertiary: palette.mintGreen,
      onTertiary: palette.inkBlack,
      error: palette.cherryRed,
      onError: palette.creamBackground,
      surface: palette.creamBackground,
      onSurface: palette.inkBlack,
      surfaceContainerHighest: palette.cardCream,
      onSurfaceVariant: palette.softBrownMuted,
      outline: palette.hairline,
      outlineVariant: palette.hairline,
      shadow: palette.warmShadow,
    );

    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: palette.inkBlack,
      displayColor: palette.inkBlack,
    );

    final displayFont = GoogleFonts.outfit();

    final textTheme = baseTextTheme.copyWith(
      displayLarge: displayFont.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.8,
        color: palette.inkBlack,
      ),
      displayMedium: displayFont.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: palette.inkBlack,
      ),
      headlineLarge: displayFont.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: palette.inkBlack,
      ),
      headlineMedium: displayFont.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: palette.inkBlack,
      ),
      headlineSmall: displayFont.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: palette.inkBlack,
      ),
      titleLarge: displayFont.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: palette.inkBlack,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: palette.inkBlack,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: palette.inkBlack,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: palette.inkBlack,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: palette.inkBlack,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: palette.softBrownMuted,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: palette.inkBlack,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.creamBackground,
      textTheme: textTheme,
      extensions: const [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.creamBackground,
        foregroundColor: palette.inkBlack,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: displayFont.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: palette.inkBlack,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.cardCream,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.lg),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.inkBlack,
          foregroundColor: palette.creamBackground,
          elevation: 0,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: ClosetteSpacing.xl,
            vertical: ClosetteSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ClosetteRadii.pill),
          ),
          textStyle: baseTextTheme.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.inkBlack,
          backgroundColor: palette.cardCream,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: ClosetteSpacing.lg,
            vertical: ClosetteSpacing.md,
          ),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ClosetteRadii.pill),
          ),
          textStyle: baseTextTheme.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.cobaltBlue,
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.cardCream,
        selectedColor: palette.powderBlue,
        checkmarkColor: palette.inkBlack,
        labelStyle: textTheme.bodyMedium!.copyWith(
          color: palette.inkBlack,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: textTheme.bodyMedium!.copyWith(
          color: palette.inkBlack,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(
          horizontal: ClosetteSpacing.md,
          vertical: ClosetteSpacing.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.pill),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.cardCream,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: ClosetteSpacing.lg,
          vertical: ClosetteSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.md),
          borderSide: BorderSide(color: palette.inkBlack, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.md),
          borderSide: BorderSide(color: palette.cherryRed, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.creamBackground,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(ClosetteRadii.xl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.creamBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.lg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.inkBlack,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.creamBackground,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.pill),
        ),
      ),
    );
  }
}
