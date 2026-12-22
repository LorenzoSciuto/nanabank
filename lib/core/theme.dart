import 'package:material_ui/material_ui.dart';

const muted = Colors.black54;
const hairline = Colors.black12;

/// Same-width digits, so amounts line up in columns.
const tabular = [FontFeature.tabularFigures()];

/// Black on white, Inter, square corners, hairline borders.
ThemeData buildTheme() {
  const scheme = ColorScheme.light(
    primary: Colors.black,
    onPrimary: Colors.white,
    secondary: Colors.black,
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: Colors.black,
    onSurfaceVariant: muted,
    surfaceTint: Colors.transparent,
    outline: hairline,
    outlineVariant: hairline,
    error: Colors.black,
  );
  final base = ThemeData(colorScheme: scheme, fontFamily: 'Inter');
  final text = base.textTheme.apply(
    bodyColor: Colors.black,
    displayColor: Colors.black,
  );
  const square = RoundedRectangleBorder();
  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    textTheme: text.copyWith(
      displayMedium: text.displayMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -1.5,
        fontFeatures: tabular,
      ),
      displaySmall: text.displaySmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -1,
        fontFeatures: tabular,
      ),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelSmall: text.labelSmall?.copyWith(
        color: muted,
        letterSpacing: 1.4,
        fontWeight: FontWeight.w500,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.black,
        letterSpacing: -0.3,
      ),
    ),
    dividerTheme: const DividerThemeData(color: hairline, space: 1),
    listTileTheme: const ListTileThemeData(iconColor: Colors.black),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.zero),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(width: 1.5),
      ),
      floatingLabelStyle: TextStyle(color: Colors.black),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: square,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: square,
        foregroundColor: Colors.black,
        side: const BorderSide(color: Colors.black),
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Colors.black,
        shape: square,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(square)),
    ),
    chipTheme: ChipThemeData(
      shape: const RoundedRectangleBorder(side: BorderSide(color: hairline)),
      showCheckmark: false,
      color: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.black : Colors.white,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      shape: square,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      shape: square,
    ),
    datePickerTheme: const DatePickerThemeData(
      backgroundColor: Colors.white,
      shape: square,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Colors.black,
      behavior: SnackBarBehavior.floating,
      shape: square,
    ),
  );
}
