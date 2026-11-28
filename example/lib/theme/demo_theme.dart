import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Brand colors from the Lens24 app icon.
const demoBrandLight = Color(0xFFE1F5FE);
const demoBrandPrimary = Color(0xFF02569B);
const demoBrandAccent = Color(0xFF54C5F8);

/// Accent passed to [CardScanOptions.frameColor] and secondary UI highlights.
const demoAccentColor = demoBrandAccent;

const motionDuration = Duration(milliseconds: 280);
const motionCurve = Curves.easeOutCubic;

ColorScheme _demoColorScheme(Brightness brightness) {
  if (brightness == Brightness.light) {
    return ColorScheme.fromSeed(
      seedColor: demoBrandPrimary,
      brightness: Brightness.light,
    ).copyWith(
      primary: demoBrandPrimary,
      onPrimary: Colors.white,
      primaryContainer: demoBrandLight,
      onPrimaryContainer: demoBrandPrimary,
      secondary: demoBrandAccent,
      onSecondary: const Color(0xFF00344D),
      secondaryContainer: demoBrandLight,
      onSecondaryContainer: demoBrandPrimary,
      tertiary: demoBrandAccent,
      onTertiary: const Color(0xFF00344D),
      surface: Colors.white,
      surfaceContainerLow: const Color(0xFFF3FBFE),
      surfaceContainerHigh: demoBrandLight,
    );
  }

  const darkSurface = Color(0xFF0B1A28);
  const darkSurfaceLow = Color(0xFF122636);

  return ColorScheme.fromSeed(
    seedColor: demoBrandAccent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: demoBrandAccent,
    onPrimary: const Color(0xFF00344D),
    primaryContainer: demoBrandPrimary,
    onPrimaryContainer: demoBrandLight,
    secondary: demoBrandAccent,
    onSecondary: const Color(0xFF00344D),
    secondaryContainer: const Color(0xFF154A6E),
    onSecondaryContainer: demoBrandLight,
    surface: darkSurface,
    surfaceContainerLow: darkSurfaceLow,
    surfaceContainerHigh: const Color(0xFF1A3045),
  );
}

ThemeData demoTheme(Brightness brightness) {
  final colorScheme = _demoColorScheme(brightness);
  const radius = BorderRadius.all(Radius.circular(16));

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: brightness == Brightness.light
        ? demoBrandLight
        : const Color(0xFF071420),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
      backgroundColor: brightness == Brightness.light
          ? demoBrandLight
          : const Color(0xFF071420),
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: demoBrandPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
  );
}
