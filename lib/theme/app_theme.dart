import 'package:flutter/material.dart';

/// Identidad "marino y ámbar": un mismo acento en modo claro y oscuro.
class AppTheme {
  AppTheme._();

  // Tokens del rediseño.
  static const ink = Color(0xFF0E2236); // texto y botón principal
  static const amber = Color(0xFFF5A524); // único acento
  static const amberSoft = Color(0xFFFFF4DC);
  static const amberText = Color(0xFF8A5A00); // ámbar legible sobre claro
  static const slate = Color(0xFF4A5B70); // texto secundario
  static const line = Color(0xFFE2E7EE);
  static const lightCanvas = Color(0xFFF3F5F8);
  static const darkCanvas = Color(0xFF0A1420);
  static const darkSurface = Color(0xFF132233);
  static const darkLine = Color(0xFF22344A);
  static const darkText = Color(0xFFE8EEF5);
  static const darkMuted = Color(0xFFA3B1C2);

  // Estados de reserva: punto + palabra, nunca solo color.
  static const pendingBg = Color(0xFFFEF3C7), pendingFg = Color(0xFF8A4B00);
  static const okBg = Color(0xFFDCFCE7), okFg = Color(0xFF166534);
  static const errorBg = Color(0xFFFDECEA), errorFg = Color(0xFF9F1D14);
  static const mutedBg = Color(0xFFEDF0F4), mutedFg = Color(0xFF3B4B5F);

  /// Corazón de favorito: rojo legible sobre fondo claro u oscuro.
  static Color favorite(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFFF8A8A)
      : const Color(0xFFD14343);

  static const radiusButton = 14.0;
  static const radiusCard = 20.0;

  // Nombres anteriores, conservados para no romper pantallas existentes.
  static const navy = ink;
  static const blue = ink;
  static const coral = amber;
  static const chipTextLight = ink;
  static const chipTextDark = darkText;
  static const paleBlue = amberSoft;
  static const gold = amber;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);
  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final surface = dark ? darkSurface : Colors.white;
    final onSurface = dark ? darkText : ink;
    final muted = dark ? darkMuted : slate;
    final outline = dark ? darkLine : line;
    final scheme = ColorScheme.fromSeed(seedColor: ink, brightness: brightness)
        .copyWith(
          primary: dark ? amber : ink,
          onPrimary: dark ? ink : Colors.white,
          primaryContainer: dark ? const Color(0xFF3A2E12) : amberSoft,
          onPrimaryContainer: dark ? amber : amberText,
          secondary: amber,
          onSecondary: ink,
          secondaryContainer: dark ? const Color(0xFF2A3F57) : amberSoft,
          onSecondaryContainer: dark ? darkText : ink,
          surface: surface,
          onSurface: onSurface,
          onSurfaceVariant: muted,
          surfaceContainerLowest: dark ? darkCanvas : Colors.white,
          surfaceContainerLow: dark ? const Color(0xFF16283B) : lightCanvas,
          surfaceContainer: dark
              ? const Color(0xFF1B2C40)
              : const Color(0xFFEDF0F4),
          surfaceContainerHigh: dark
              ? const Color(0xFF213448)
              : const Color(0xFFE6EAF0),
          surfaceContainerHighest: dark
              ? const Color(0xFF2A3F57)
              : const Color(0xFFE2E7EE),
          outline: dark ? const Color(0xFF3B5470) : const Color(0xFFC5CED9),
          outlineVariant: outline,
          error: dark ? const Color(0xFFFF8A80) : const Color(0xFFB42318),
        );
    final primaryFg = dark ? ink : Colors.white;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusButton),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Lato',
      scaffoldBackgroundColor: dark ? darkCanvas : lightCanvas,
      textTheme: Typography.material2021().black.apply(
        fontFamily: 'Lato',
        bodyColor: onSurface,
        displayColor: onSurface,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: BorderSide(color: outline),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? darkCanvas : lightCanvas,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Lato',
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusButton),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusButton),
          borderSide: BorderSide(
            color: dark ? const Color(0xFF2E4661) : const Color(0xFFD5DCE5),
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusButton),
          borderSide: BorderSide(color: dark ? amber : ink, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: dark ? amber : ink,
          foregroundColor: primaryFg,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          shape: buttonShape,
          textStyle: const TextStyle(
            fontFamily: 'Lato',
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          minimumSize: const Size(48, 48),
          side: BorderSide(
            color: dark ? const Color(0xFF3B5470) : ink,
            width: 1.5,
          ),
          shape: buttonShape,
          textStyle: const TextStyle(
            fontFamily: 'Lato',
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: dark ? amber : ink,
          textStyle: const TextStyle(
            fontFamily: 'Lato',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(
          color: dark ? const Color(0xFF2E4661) : const Color(0xFFD5DCE5),
        ),
        labelStyle: TextStyle(
          fontFamily: 'Lato',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        backgroundColor: surface,
        selectedColor: dark ? darkText : ink,
        secondaryLabelStyle: TextStyle(
          fontFamily: 'Lato',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: dark ? ink : Colors.white,
        ),
        checkmarkColor: dark ? ink : Colors.white,
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(buttonShape),
          side: WidgetStatePropertyAll(BorderSide(color: outline)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? (dark ? const Color(0xFF2A3F57) : Colors.white)
                : (dark ? darkSurface : const Color(0xFFE6EAF0)),
          ),
          foregroundColor: WidgetStatePropertyAll(onSurface),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: 'Lato', fontWeight: FontWeight.w800),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: outline, space: 24),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusButton),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
