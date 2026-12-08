import 'package:flutter/material.dart';

class ErgonPalette {
  static const orange600 = Color(0xFFE85D1A);
  static const orangeHover = Color(0xFFD04F12);
  static const tangerine500 = Color(0xFFF27B21);
  static const marigold500 = Color(0xFFF79B26);
  static const yellow400 = Color(0xFFFBBF24);
  static const canary300 = Color(0xFFFDE047);
  static const butter100 = Color(0xFFFEF3C7);
}

@immutable
class ErgonColors extends ThemeExtension<ErgonColors> {
  final Color canvas;
  final Color canvasSubtle;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color borderStrong;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color brand;
  final Color brandSoft;
  final Color brandBorder;
  final Color yolk;
  final Color yolkSoft;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color dangerBorder;

  const ErgonColors({
    required this.canvas,
    required this.canvasSubtle,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.borderStrong,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.brand,
    required this.brandSoft,
    required this.brandBorder,
    required this.yolk,
    required this.yolkSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.dangerBorder,
  });

  static const light = ErgonColors(
    canvas: Color(0xFFFAF7F2),
    canvasSubtle: Color(0xFFF3ECE2),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF6F0E7),
    border: Color(0xFFE8DFD2),
    borderStrong: Color(0xFFD5C8B6),
    ink: Color(0xFF1C1917),
    inkSecondary: Color(0xFF57534E),
    inkMuted: Color(0xFF878078),
    brand: ErgonPalette.orange600,
    brandSoft: Color(0xFFFEF0E6),
    brandBorder: Color(0xFFF8CEB0),
    yolk: ErgonPalette.yellow400,
    yolkSoft: Color(0xFFFEF7DC),
    success: Color(0xFF1E8758),
    successSoft: Color(0xFFE8F6EF),
    warning: Color(0xFFC9770C),
    warningSoft: Color(0xFFFEF4DF),
    danger: Color(0xFFC93B2B),
    dangerSoft: Color(0xFFFDECEB),
    dangerBorder: Color(0xFFF5C2BC),
  );

  static const dark = ErgonColors(
    canvas: Color(0xFF141210),
    canvasSubtle: Color(0xFF1D1A16),
    surface: Color(0xFF211D19),
    surfaceMuted: Color(0xFF2B2621),
    border: Color(0xFF352F29),
    borderStrong: Color(0xFF4A4239),
    ink: Color(0xFFF5F1EB),
    inkSecondary: Color(0xFFB8B0A6),
    inkMuted: Color(0xFF867E75),
    brand: Color(0xFFF57C33),
    brandSoft: Color(0x29F57C33),
    brandBorder: Color(0x5CF57C33),
    yolk: ErgonPalette.yellow400,
    yolkSoft: Color(0x26FBBF24),
    success: Color(0xFF3AC082),
    successSoft: Color(0x263AC082),
    warning: Color(0xFFF5A623),
    warningSoft: Color(0x29F5A623),
    danger: Color(0xFFF06455),
    dangerSoft: Color(0x29F06455),
    dangerBorder: Color(0x5CF06455),
  );

  static ErgonColors of(BuildContext context) {
    return Theme.of(context).extension<ErgonColors>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  ErgonColors copyWith({Color? brand}) => this;

  @override
  ErgonColors lerp(ThemeExtension<ErgonColors>? other, double t) {
    if (other is! ErgonColors) return this;
    return t < 0.5 ? this : other;
  }
}

class ErgonTheme {
  static ThemeData get light => _build(ErgonColors.light, Brightness.light);
  static ThemeData get dark => _build(ErgonColors.dark, Brightness.dark);

  static TextStyle tabular(TextStyle? base) {
    return (base ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData _build(ErgonColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.brand,
      onPrimary: Colors.white,
      primaryContainer: c.brandSoft,
      onPrimaryContainer: c.brand,
      secondary: ErgonPalette.marigold500,
      onSecondary: Colors.white,
      secondaryContainer: c.warningSoft,
      onSecondaryContainer: c.warning,
      error: c.danger,
      onError: Colors.white,
      errorContainer: c.dangerSoft,
      onErrorContainer: c.danger,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.inkSecondary,
      outline: c.borderStrong,
      outlineVariant: c.border,
      surfaceContainerHighest: c.surfaceMuted,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c.border, width: 1.5),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      hintColor: c.inkMuted,
      dividerColor: c.border,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: c.ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        labelStyle: TextStyle(color: c.inkSecondary, fontSize: 14),
        hintStyle: TextStyle(color: c.inkMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.brand, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.danger, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.brand,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.brand,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.surface,
          foregroundColor: c.ink,
          side: BorderSide(color: c.borderStrong, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.brand,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? c.brandSoft
                : c.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? c.brand
                : c.inkSecondary;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: c.border)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.brand,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: const StadiumBorder(),
        extendedTextStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        indicatorColor: c.brandSoft,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected) ? c.brand : c.inkMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: states.contains(WidgetState.selected) ? c.brand : c.inkMuted,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1),
    );
  }
}
