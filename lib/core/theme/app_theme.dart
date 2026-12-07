import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'board_theme.dart';

/// Theme extension that carries the active [BoardTheme] to every widget.
class GameTheme extends ThemeExtension<GameTheme> {
  const GameTheme({required this.board});

  final BoardTheme board;

  static GameTheme of(BuildContext context) =>
      Theme.of(context).extension<GameTheme>() ?? const GameTheme(board: BoardTheme.jungle);

  @override
  GameTheme copyWith({BoardTheme? board}) => GameTheme(board: board ?? this.board);

  @override
  GameTheme lerp(ThemeExtension<GameTheme>? other, double t) => t < 0.5 ? this : (other as GameTheme? ?? this);
}

extension GameThemeContext on BuildContext {
  BoardTheme get boardTheme => GameTheme.of(this).board;

  /// Accent that stays readable: the bright accent on dark backgrounds, the
  /// deeper accent on light ones.
  Color get accent => Theme.of(this).brightness == Brightness.dark ? boardTheme.accent : boardTheme.accentInk;
}

/// Builds Material themes from a [BoardTheme]. Display font: Fredoka,
/// body: Nunito (bundled by `google_fonts` at build time when available,
/// system fallback otherwise).
class AppTheme {
  AppTheme._();

  /// Tests switch this off: loading bundled fonts schedules system-font
  /// callbacks that outlive a widget test.
  static bool fontsEnabled = true;

  static ThemeData dark([BoardTheme board = BoardTheme.jungle]) => build(board, Brightness.dark);
  static ThemeData light([BoardTheme board = BoardTheme.jungle]) => build(board, Brightness.light);

  static TextTheme _text(TextTheme base, Color body, Color display) {
    if (!fontsEnabled) {
      final plain = base.apply(bodyColor: body, displayColor: display);
      return plain.copyWith(
        headlineMedium: plain.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        headlineSmall: plain.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        titleLarge: plain.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        titleMedium: plain.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        labelLarge: plain.labelLarge?.copyWith(fontWeight: FontWeight.w800),
      );
    }
    final t = GoogleFonts.nunitoTextTheme(base).apply(bodyColor: body, displayColor: display);
    TextStyle? d(TextStyle? s, double size, FontWeight w) =>
        GoogleFonts.fredoka(textStyle: s, fontSize: size, fontWeight: w, color: display);
    return t.copyWith(
      displayLarge: d(t.displayLarge, 56, FontWeight.w700),
      displayMedium: d(t.displayMedium, 44, FontWeight.w700),
      displaySmall: d(t.displaySmall, 36, FontWeight.w700),
      headlineLarge: d(t.headlineLarge, 32, FontWeight.w700),
      headlineMedium: d(t.headlineMedium, 28, FontWeight.w700),
      headlineSmall: d(t.headlineSmall, 24, FontWeight.w600),
      titleLarge: d(t.titleLarge, 22, FontWeight.w600),
      titleMedium: GoogleFonts.nunito(textStyle: t.titleMedium, fontWeight: FontWeight.w800, color: body),
      labelLarge: GoogleFonts.nunito(textStyle: t.labelLarge, fontWeight: FontWeight.w800, color: body),
    );
  }

  static TextStyle _display({double? fontSize, FontWeight? fontWeight, double? letterSpacing, Color? color}) => fontsEnabled
      ? GoogleFonts.fredoka(fontSize: fontSize, fontWeight: fontWeight, letterSpacing: letterSpacing, color: color)
      : TextStyle(fontSize: fontSize, fontWeight: fontWeight, letterSpacing: letterSpacing, color: color);

  static TextStyle _body({FontWeight? fontWeight, Color? color}) =>
      fontsEnabled ? GoogleFonts.nunito(fontWeight: fontWeight, color: color) : TextStyle(fontWeight: fontWeight, color: color);

  static ThemeData build(BoardTheme board, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: board.accent,
      brightness: brightness,
      primary: board.accent,
      secondary: board.secondary,
      surface: isDark ? board.surface : board.bgTopLight,
    );
    final bodyColor = isDark ? AppColors.cream : board.cellNumber;
    final accentText = isDark ? board.accent : board.accentInk;
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: brightness);
    final onAccent = ThemeData.estimateBrightnessForColor(board.accent) == Brightness.dark ? Colors.white : board.bgBottom;
    return base.copyWith(
      scaffoldBackgroundColor: isDark ? board.bgBottom : board.bgBottomLight,
      textTheme: _text(base.textTheme, bodyColor, isDark ? AppColors.cream : board.cellNumber),
      hintColor: isDark ? AppColors.cream.withValues(alpha: 0.65) : board.cellNumber.withValues(alpha: 0.6),
      iconTheme: IconThemeData(color: accentText),
      extensions: [GameTheme(board: board)],
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: board.accent,
          foregroundColor: onAccent,
          elevation: 8,
          shadowColor: board.accentDark.withValues(alpha: 0.6),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          textStyle: _display(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: bodyColor,
          side: BorderSide(color: board.accent.withValues(alpha: 0.8), width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: _display(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: accentText, textStyle: _body(fontWeight: FontWeight.w800)),
      ),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: board.accent,
        backgroundColor: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.7),
        labelStyle: _body(fontWeight: FontWeight.w800, color: bodyColor),
        side: BorderSide(color: accentText.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      cardTheme: CardThemeData(
        color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.75),
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: (isDark ? Colors.white : accentText).withValues(alpha: isDark ? 0.3 : 0.5), width: 1.4),
        ),
      ),
      listTileTheme: ListTileThemeData(iconColor: accentText, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: accentText.withValues(alpha: 0.5))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: accentText.withValues(alpha: 0.5))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: accentText, width: 2)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? board.surface : board.bgTopLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        titleTextStyle: _display(fontSize: 24, fontWeight: FontWeight.w600, color: bodyColor),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: _display(color: accentText, fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 1.5),
        iconTheme: IconThemeData(color: accentText),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? board.accent : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? board.accent.withValues(alpha: 0.45) : null),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: board.accent,
          selectedForegroundColor: onAccent,
          foregroundColor: bodyColor,
          backgroundColor: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.7),
          side: BorderSide(color: accentText.withValues(alpha: 0.6)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(backgroundColor: board.surface, contentTextStyle: _body(color: AppColors.cream, fontWeight: FontWeight.w700)),
    );
  }

  /// Kept for callers that only need the gradient.
  static BoxDecoration background(BuildContext context) =>
      BoxDecoration(gradient: context.boardTheme.background(Theme.of(context).brightness));
}

/// Page transition used app-wide: fade + slight rise.
class AppRoute<T> extends PageRouteBuilder<T> {
  AppRoute({required WidgetBuilder builder})
      : super(
          pageBuilder: (context, _, _) => builder(context),
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          transitionsBuilder: (_, anim, _, child) {
            final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved),
                child: ScaleTransition(scale: Tween(begin: 0.98, end: 1.0).animate(curved), child: child),
              ),
            );
          },
        );
}
