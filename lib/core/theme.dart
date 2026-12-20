import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';

/// Custom theme extension holding Closette's cozy café palette so widgets
/// never hardcode hex values.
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
  });

  final Color creamBackground;
  final Color cardCream;
  final Color powderBlue;
  final Color deepBlue;
  final Color cherryRed;
  final Color softBrown;
  final Color softBrownMuted;
  final Color warmShadow;
  final Color blushTint;
  final Color butterTint;
  final Color sageTint;

  static const ClosetteColors light = ClosetteColors(
    creamBackground: Color(0xFFFBF4E4),
    cardCream: Color(0xFFFFFAEE),
    powderBlue: Color(0xFFA9C9E6),
    deepBlue: Color(0xFF3F6C95),
    cherryRed: Color(0xFFC23B3B),
    softBrown: Color(0xFF5A4A42),
    softBrownMuted: Color(0xFF8C7A70),
    warmShadow: Color(0x1F5A4A42),
    blushTint: Color(0xFFF8E1E4),
    butterTint: Color(0xFFFAEDC6),
    sageTint: Color(0xFFE3EFE0),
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
  static TextStyle handwrittenStyle(
    BuildContext context, {
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) {
    final colors = context.closetteColors;
    return GoogleFonts.caveat(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? colors.deepBlue,
    );
  }

  static ThemeData light() {
    const palette = ClosetteColors.light;

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: palette.powderBlue,
      onPrimary: palette.deepBlue,
      primaryContainer: palette.powderBlue.withValues(alpha: 0.35),
      onPrimaryContainer: palette.deepBlue,
      secondary: palette.cherryRed,
      onSecondary: palette.cardCream,
      secondaryContainer: palette.blushTint,
      onSecondaryContainer: palette.cherryRed,
      tertiary: palette.butterTint,
      onTertiary: palette.softBrown,
      error: palette.cherryRed,
      onError: palette.cardCream,
      surface: palette.creamBackground,
      onSurface: palette.softBrown,
      surfaceContainerHighest: palette.cardCream,
      onSurfaceVariant: palette.softBrownMuted,
      outline: palette.softBrown,
      outlineVariant: palette.softBrown.withValues(alpha: 0.25),
      shadow: palette.warmShadow,
    );

    final baseTextTheme = GoogleFonts.nunitoTextTheme().apply(
      bodyColor: palette.softBrown,
      displayColor: palette.softBrown,
    );

    final headingFont = GoogleFonts.fredoka();

    final textTheme = baseTextTheme.copyWith(
      displayLarge: headingFont.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w600,
        color: palette.softBrown,
      ),
      displayMedium: headingFont.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: palette.softBrown,
      ),
      headlineLarge: headingFont.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: palette.softBrown,
      ),
      headlineMedium: headingFont.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: palette.softBrown,
      ),
      headlineSmall: headingFont.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: palette.softBrown,
      ),
      titleLarge: headingFont.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: palette.softBrown,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: palette.softBrown,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: palette.softBrown,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: palette.softBrown,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: palette.softBrown,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: palette.softBrownMuted,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: palette.softBrown,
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
        foregroundColor: palette.softBrown,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: headingFont.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: palette.softBrown,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.cardCream,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.lg),
          side: BorderSide(color: palette.softBrown, width: 1.4),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.cherryRed,
          foregroundColor: palette.cardCream,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: ClosetteSpacing.xl,
            vertical: ClosetteSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ClosetteRadii.pill),
            side: BorderSide(color: palette.softBrown, width: 1.4),
          ),
          textStyle: headingFont.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.softBrown,
          backgroundColor: palette.cardCream,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: ClosetteSpacing.lg,
            vertical: ClosetteSpacing.md,
          ),
          side: BorderSide(color: palette.softBrown, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ClosetteRadii.pill),
          ),
          textStyle: headingFont.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.deepBlue,
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.cardCream,
        selectedColor: palette.powderBlue,
        labelStyle: textTheme.bodyMedium!,
        secondaryLabelStyle: textTheme.bodyMedium!.copyWith(
          color: palette.deepBlue,
          fontWeight: FontWeight.w800,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: ClosetteSpacing.md,
          vertical: ClosetteSpacing.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.pill),
          side: BorderSide(color: palette.softBrown, width: 1.2),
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
          borderSide: BorderSide(color: palette.softBrown, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.md),
          borderSide: BorderSide(color: palette.softBrown, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.md),
          borderSide: BorderSide(color: palette.deepBlue, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.md),
          borderSide: BorderSide(color: palette.cherryRed, width: 1.6),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.cardCream,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(ClosetteRadii.xl),
          ),
          side: BorderSide(color: palette.softBrown, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.cardCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.lg),
          side: BorderSide(color: palette.softBrown, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.softBrown,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.cardCream,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClosetteRadii.md),
        ),
      ),
    );
  }
}
