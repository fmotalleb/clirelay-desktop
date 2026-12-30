import 'package:material_ui/material_ui.dart';

ThemeData companionTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff3654cf),
        brightness: brightness,
      ).copyWith(
        surface: dark ? const Color(0xff191e29) : Colors.white,
        primary: dark ? const Color(0xffacbdff) : const Color(0xff344fc2),
        outlineVariant: dark
            ? const Color(0xff343b4a)
            : const Color(0xffdfe3ed),
      );
  return ThemeData(
    colorScheme: colors,
    useMaterial3: true,
    scaffoldBackgroundColor: dark
        ? const Color(0xff10141c)
        : const Color(0xfff5f7fb),
    visualDensity: VisualDensity.compact,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(92, 42),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  );
}
