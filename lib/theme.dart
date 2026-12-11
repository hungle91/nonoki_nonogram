import 'package:material_ui/material_ui.dart';

// Typed by hand from docs/ui_ux_design/tokens.json (design-system.md G1).

class _Roles {
  const _Roles({
    required this.surface,
    required this.surfaceRaised,
    required this.surfacePressed,
    required this.text,
    required this.textMuted,
    required this.outline,
    required this.accent,
    required this.onAccent,
    required this.accentTint,
    required this.danger,
    required this.onDanger,
    required this.scrim,
    required this.board,
  });
  final Color surface, surfaceRaised, surfacePressed, text, textMuted, outline;
  final Color accent, onAccent, accentTint, danger, onDanger, scrim;
  final BoardColors board;
}

const _light = _Roles(
  surface: Color(0xFFFAFAF7),
  surfaceRaised: Color(0xFFFFFFFF),
  surfacePressed: Color(0xFFEEEFEC),
  text: Color(0xFF1A1C1E),
  textMuted: Color(0xFF5C6066),
  outline: Color(0xFFD8DADD),
  accent: Color(0xFF3D4FB8),
  onAccent: Color(0xFFFFFFFF),
  accentTint: Color(0x293D4FB8),
  danger: Color(0xFFB3261E),
  onDanger: Color(0xFFFFFFFF),
  scrim: Color(0x66000000),
  board: BoardColors(
    cellFilled: Color(0xFF1A1C1E),
    cellX: Color(0xFF8A9097),
    line: Color(0xFFC9CCD1),
    lineMajor: Color(0xFF6B7078),
    clue: Color(0xFF1A1C1E),
  ),
);

const _dark = _Roles(
  surface: Color(0xFF121416),
  surfaceRaised: Color(0xFF1C1F22),
  surfacePressed: Color(0xFF25292D),
  text: Color(0xFFE6E8EA),
  textMuted: Color(0xFF9BA1A8),
  outline: Color(0xFF33383D),
  accent: Color(0xFF9AA8FF),
  onAccent: Color(0xFF121416),
  accentTint: Color(0x299AA8FF),
  danger: Color(0xFFF2B8B5),
  onDanger: Color(0xFF601410),
  scrim: Color(0x99000000),
  board: BoardColors(
    cellFilled: Color(0xFFE6E8EA),
    cellX: Color(0xFF7A828A),
    line: Color(0xFF33383D),
    lineMajor: Color(0xFF7A828A),
    clue: Color(0xFFE6E8EA),
  ),
);

const _paper = _Roles(
  surface: Color(0xFFF3EAD8),
  surfaceRaised: Color(0xFFFAF3E3),
  surfacePressed: Color(0xFFE6DAC2),
  text: Color(0xFF3A2F22),
  textMuted: Color(0xFF665947),
  outline: Color(0xFFD5C7AC),
  accent: Color(0xFF2F4A8A),
  onAccent: Color(0xFFFAF3E3),
  accentTint: Color(0x292F4A8A),
  danger: Color(0xFF9C2B1F),
  onDanger: Color(0xFFFAF3E3),
  scrim: Color(0x663A2F22),
  board: BoardColors(
    cellFilled: Color(0xFF3A2F22),
    cellX: Color(0xFF8C7B62),
    line: Color(0xFFD5C7AC),
    lineMajor: Color(0xFF8C7B62),
    clue: Color(0xFF3A2F22),
  ),
);

/// Board-only color roles (design-system.md section 4.3).
class BoardColors extends ThemeExtension<BoardColors> {
  const BoardColors({
    required this.cellFilled,
    required this.cellX,
    required this.line,
    required this.lineMajor,
    required this.clue,
  });
  final Color cellFilled, cellX, line, lineMajor, clue;

  static BoardColors of(BuildContext context) =>
      Theme.of(context).extension<BoardColors>()!;

  @override
  BoardColors copyWith() => this;

  @override
  BoardColors lerp(BoardColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

abstract final class Motion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 200);
  static const slow = Duration(milliseconds: 400);
  static const pieceDrop = Duration(milliseconds: 800);
  static const standard = Cubic(0.2, 0, 0, 1);
  static const enter = Cubic(0.05, 0.7, 0.1, 1);
}

const tabular = [FontFeature.tabularFigures()];

/// [name] is `light`, `dark` or `paper`.
ThemeData buildTheme(String name, {required bool effects}) {
  final r = switch (name) { 'dark' => _dark, 'paper' => _paper, _ => _light };
  final brightness = name == 'dark' ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme(
    brightness: brightness,
    surface: r.surface,
    surfaceContainerLowest: r.surfaceRaised,
    surfaceContainerLow: r.surfaceRaised,
    surfaceContainer: r.surfaceRaised,
    surfaceContainerHigh: r.surfaceRaised,
    surfaceContainerHighest: r.surfacePressed,
    surfaceTint: Colors.transparent,
    onSurface: r.text,
    onSurfaceVariant: r.textMuted,
    outline: r.textMuted,
    outlineVariant: r.outline,
    primary: r.accent,
    onPrimary: r.onAccent,
    primaryContainer: r.accentTint,
    onPrimaryContainer: r.text,
    secondary: r.accent,
    onSecondary: r.onAccent,
    secondaryContainer: r.accentTint,
    onSecondaryContainer: r.text,
    error: r.danger,
    onError: r.onDanger,
    scrim: r.scrim,
    inverseSurface: r.text,
    onInverseSurface: r.surface,
  );
  TextStyle style(double size, double line, FontWeight w) =>
      TextStyle(fontSize: size, height: line / size, fontWeight: w, color: r.text);
  final text = TextTheme(
    displaySmall: style(32, 40, FontWeight.w600),
    titleLarge: style(22, 28, FontWeight.w600),
    titleMedium: style(18, 24, FontWeight.w600),
    bodyLarge: style(16, 24, FontWeight.w400),
    bodyMedium: style(16, 24, FontWeight.w400),
    labelLarge: style(14, 20, FontWeight.w500),
    bodySmall: style(12, 16, FontWeight.w500),
    labelSmall: style(12, 16, FontWeight.w500),
  );
  const rounded = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8)));
  const buttonSize = Size(48, 48);
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Inter', // bundled in assets/fonts, weights 400/500/600 (design-system.md 6)
    textTheme: text,
    scaffoldBackgroundColor: r.surface,
    extensions: [r.board],
    appBarTheme: AppBarTheme(
      backgroundColor: r.surface,
      foregroundColor: r.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: r.surfaceRaised,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        side: BorderSide(color: r.outline),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize, shape: rounded),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: rounded,
        foregroundColor: r.text,
        side: BorderSide(color: r.textMuted),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: r.surfaceRaised,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: r.text,
      contentTextStyle: text.bodyMedium?.copyWith(color: r.surface),
      shape: rounded,
      behavior: SnackBarBehavior.floating,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: r.text,
      unselectedLabelColor: r.textMuted,
      indicatorColor: r.accent,
      labelStyle: text.labelLarge,
    ),
    dividerTheme: DividerThemeData(color: r.outline, space: 1),
    pageTransitionsTheme: effects
        ? const PageTransitionsTheme()
        : const PageTransitionsTheme(builders: {
            TargetPlatform.android: _NoTransition(),
            TargetPlatform.iOS: _NoTransition(),
          }),
  );
}

class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context,
          Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      child;
}
