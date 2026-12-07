import 'package:flutter/material.dart';

/// Brand colors shared by the light and dark themes.
abstract final class ClinicBrand {
  static const seed = Color(0xff0d9488);
  static const teal = Color(0xff0d9488);
  static const sky = Color(0xff0284c7);
  static const deepTeal = Color(0xff134e4a);
  static const deepSky = Color(0xff0c4a6e);

  /// The brand gradient used by the logo mark and hero banners.
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [teal, sky],
  );
}

/// One queue status color pair: a strong accent and a soft container.
@immutable
class StatusTone {
  const StatusTone(this.accent, this.container, this.onContainer);
  final Color accent;
  final Color container;
  final Color onContainer;

  static StatusTone lerp(StatusTone a, StatusTone b, double t) => StatusTone(
    Color.lerp(a.accent, b.accent, t)!,
    Color.lerp(a.container, b.container, t)!,
    Color.lerp(a.onContainer, b.onContainer, t)!,
  );
}

/// Semantic colors that Material's [ColorScheme] does not cover.
@immutable
class ClinicPalette extends ThemeExtension<ClinicPalette> {
  const ClinicPalette({
    required this.waiting,
    required this.called,
    required this.deferred,
    required this.completed,
    required this.danger,
    required this.heroGradient,
    required this.onHero,
  });

  final StatusTone waiting;
  final StatusTone called;
  final StatusTone deferred;
  final StatusTone completed;
  final StatusTone danger;
  final Gradient heroGradient;
  final Color onHero;

  static const light = ClinicPalette(
    waiting: StatusTone(
      Color(0xff0284c7),
      Color(0xffe0f2fe),
      Color(0xff0c4a6e),
    ),
    called: StatusTone(Color(0xff059669), Color(0xffd1fae5), Color(0xff064e3b)),
    deferred: StatusTone(
      Color(0xffd97706),
      Color(0xfffef3c7),
      Color(0xff78350f),
    ),
    completed: StatusTone(
      Color(0xff64748b),
      Color(0xffe2e8f0),
      Color(0xff334155),
    ),
    danger: StatusTone(Color(0xffdc2626), Color(0xfffee2e2), Color(0xff7f1d1d)),
    heroGradient: ClinicBrand.gradient,
    onHero: Colors.white,
  );

  static const dark = ClinicPalette(
    waiting: StatusTone(
      Color(0xff38bdf8),
      Color(0xff0c2d44),
      Color(0xffbae6fd),
    ),
    called: StatusTone(Color(0xff34d399), Color(0xff0b3328), Color(0xffa7f3d0)),
    deferred: StatusTone(
      Color(0xfffbbf24),
      Color(0xff3a2a0b),
      Color(0xfffde68a),
    ),
    completed: StatusTone(
      Color(0xff94a3b8),
      Color(0xff1f2937),
      Color(0xffcbd5e1),
    ),
    danger: StatusTone(Color(0xfff87171), Color(0xff3b1517), Color(0xfffecaca)),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [ClinicBrand.deepTeal, ClinicBrand.deepSky],
    ),
    onHero: Colors.white,
  );

  static ClinicPalette of(BuildContext context) =>
      Theme.of(context).extension<ClinicPalette>() ?? light;

  @override
  ClinicPalette copyWith({
    StatusTone? waiting,
    StatusTone? called,
    StatusTone? deferred,
    StatusTone? completed,
    StatusTone? danger,
    Gradient? heroGradient,
    Color? onHero,
  }) => ClinicPalette(
    waiting: waiting ?? this.waiting,
    called: called ?? this.called,
    deferred: deferred ?? this.deferred,
    completed: completed ?? this.completed,
    danger: danger ?? this.danger,
    heroGradient: heroGradient ?? this.heroGradient,
    onHero: onHero ?? this.onHero,
  );

  @override
  ClinicPalette lerp(ClinicPalette? other, double t) {
    if (other == null) return this;
    return ClinicPalette(
      waiting: StatusTone.lerp(waiting, other.waiting, t),
      called: StatusTone.lerp(called, other.called, t),
      deferred: StatusTone.lerp(deferred, other.deferred, t),
      completed: StatusTone.lerp(completed, other.completed, t),
      danger: StatusTone.lerp(danger, other.danger, t),
      heroGradient: Gradient.lerp(heroGradient, other.heroGradient, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
    );
  }
}

ThemeData clinicTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    brightness: brightness,
    seedColor: ClinicBrand.seed,
    dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
  );
  final colorScheme = base.copyWith(
    primary: dark ? const Color(0xff5eead4) : const Color(0xff0f766e),
    onPrimary: dark ? const Color(0xff042f2e) : Colors.white,
    primaryContainer: dark ? const Color(0xff134e4a) : const Color(0xffccfbf1),
    onPrimaryContainer: dark
        ? const Color(0xffccfbf1)
        : const Color(0xff042f2e),
    secondary: dark ? const Color(0xff7dd3fc) : const Color(0xff0369a1),
    secondaryContainer: dark
        ? const Color(0xff0c3550)
        : const Color(0xffe0f2fe),
    onSecondaryContainer: dark
        ? const Color(0xffe0f2fe)
        : const Color(0xff082f49),
    tertiary: dark ? const Color(0xff6ee7b7) : const Color(0xff047857),
    tertiaryContainer: dark ? const Color(0xff0b3328) : const Color(0xffd1fae5),
    onTertiaryContainer: dark
        ? const Color(0xffa7f3d0)
        : const Color(0xff064e3b),
    error: dark ? const Color(0xfff87171) : const Color(0xffdc2626),
    errorContainer: dark ? const Color(0xff3b1517) : const Color(0xfffee2e2),
    onErrorContainer: dark ? const Color(0xfffecaca) : const Color(0xff7f1d1d),
    surface: dark ? const Color(0xff0a1214) : const Color(0xfff4f8f8),
    onSurface: dark ? const Color(0xffe3eeee) : const Color(0xff0f1d1f),
    onSurfaceVariant: dark ? const Color(0xff94a8a8) : const Color(0xff52676a),
    surfaceContainerLowest: dark ? const Color(0xff060c0d) : Colors.white,
    surfaceContainerLow: dark ? const Color(0xff101b1d) : Colors.white,
    surfaceContainer: dark ? const Color(0xff152225) : const Color(0xffecf3f3),
    surfaceContainerHigh: dark
        ? const Color(0xff1b2a2d)
        : const Color(0xffe4eded),
    surfaceContainerHighest: dark
        ? const Color(0xff233538)
        : const Color(0xffdae6e6),
    outline: dark ? const Color(0xff415a5d) : const Color(0xffbfd0d1),
    outlineVariant: dark ? const Color(0xff1f3134) : const Color(0xffdde8e8),
  );

  final radius = BorderRadius.circular(16);
  final typography = Typography.material2021();
  final baseText = typography.englishLike
      .merge(dark ? typography.white : typography.black)
      .apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      );
  final textTheme = baseText.copyWith(
    displaySmall: baseText.displaySmall?.copyWith(
      fontWeight: FontWeight.w900,
      letterSpacing: -1,
    ),
    headlineMedium: baseText.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    headlineSmall: baseText.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
    ),
    titleLarge: baseText.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
    ),
    titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    titleSmall: baseText.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    labelLarge: baseText.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
  );

  const buttonSize = Size(64, 48);
  final buttonShape = RoundedRectangleBorder(borderRadius: radius);
  final inverseSurface = dark
      ? colorScheme.surfaceContainerHighest
      : const Color(0xff12292b);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: colorScheme.surface,
    extensions: [dark ? ClinicPalette.dark : ClinicPalette.light],
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: colorScheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.error, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        side: BorderSide(color: colorScheme.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, 48),
        textStyle: textTheme.labelLarge,
        selectedBackgroundColor: colorScheme.primaryContainer,
        selectedForegroundColor: colorScheme.onPrimaryContainer,
        side: BorderSide(color: colorScheme.outline),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colorScheme.primary,
      linearTrackColor: colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(8),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: inverseSurface,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
  );
}
