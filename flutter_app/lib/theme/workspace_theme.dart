import 'package:material_ui/material_ui.dart';

class WorkspaceTheme {
  WorkspaceTheme._();

  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    const seed = Color(0xFF417A55);
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    ).copyWith(
      primary: dark ? const Color(0xFFD0F989) : const Color(0xFF246447),
      onPrimary: dark ? const Color(0xFF14220D) : Colors.white,
      secondary: dark ? const Color(0xFF8CE6C1) : const Color(0xFF357F70),
      tertiary: dark ? const Color(0xFFD0F989) : const Color(0xFF66852D),
      surface: dark ? const Color(0xFF18231D) : const Color(0xFFFDFEF9),
      surfaceContainer:
          dark ? const Color(0xFF1B2C22) : const Color(0xFFF8FAF3),
      surfaceContainerHigh:
          dark ? const Color(0xFF223329) : const Color(0xFFF1F5EC),
      surfaceContainerHighest:
          dark ? const Color(0xFF2B3D31) : const Color(0xFFE5EDE1),
      outlineVariant: dark ? const Color(0x35D8F6D8) : const Color(0x260E3023),
      onSurface: dark ? const Color(0xFFF5F8F1) : const Color(0xFF17271E),
      onSurfaceVariant:
          dark ? const Color(0xFFB4C7B8) : const Color(0xFF53675A),
      error: dark ? const Color(0xFFFF7B7B) : const Color(0xFFD94A5A),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      splashFactory: InkRipple.splashFactory,
    );

    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );

    return base.copyWith(
      scaffoldBackgroundColor:
          dark ? const Color(0xFF0B1510) : const Color(0xFFF0F3EA),
      dividerColor: scheme.outlineVariant,
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textTheme: base.textTheme
          .apply(
            bodyColor: scheme.onSurface,
            displayColor: scheme.onSurface,
          )
          .copyWith(
            headlineLarge: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              height: 1.06,
              letterSpacing: -1.3,
              color: scheme.onSurface,
            ),
            headlineMedium: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              color: scheme.onSurface,
            ),
            titleLarge: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
            titleMedium: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
            bodyMedium: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: scheme.onSurface,
            ),
            bodySmall: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: scheme.onSurfaceVariant,
            ),
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0x731B2B28) : const Color(0xFFF8FAF3),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary.withValues(alpha: .55)),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        useIndicator: true,
        indicatorColor: scheme.primary.withValues(alpha: .16),
        indicatorShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        selectedIconTheme: IconThemeData(color: scheme.primary, size: 22),
        unselectedIconTheme:
            IconThemeData(color: scheme.onSurfaceVariant, size: 22),
        selectedLabelTextStyle: TextStyle(
            color: scheme.onSurface, fontSize: 13, fontWeight: FontWeight.w700),
        unselectedLabelTextStyle:
            TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: .16),
        height: 66,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        elevation: 8,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: shape,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          minimumSize: const Size(0, 46),
          side: BorderSide(color: scheme.outlineVariant),
          backgroundColor:
              dark ? const Color(0x1AF5FFF8) : const Color(0x80FFFFFF),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: shape,
          foregroundColor: scheme.primary,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
    );
  }
}
