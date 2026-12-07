import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Scales down on press with a springy release. Works with touch and mouse.
class BouncyTap extends StatefulWidget {
  const BouncyTap({super.key, required this.child, this.onTap, this.pressedScale = 0.95, this.hoverScale = 1.03});

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final double hoverScale;

  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap> {
  bool _down = false;
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final scale = !enabled ? 1.0 : (_down ? widget.pressedScale : (_hover ? widget.hoverScale : 1.0));
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: scale,
          duration: Duration(milliseconds: _down ? 80 : 260),
          curve: _down ? Curves.easeOut : Curves.elasticOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Frosted glass panel: blurred backdrop, translucent fill, gradient edge
/// highlight and a soft coloured shadow. The basic building block of the UI.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = 24,
    this.tint,
    this.borderColor,
    this.blur = 14,
    this.glow = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  /// Colour mixed into the glass (defaults to white).
  final Color? tint;
  final Color? borderColor;
  final double blur;

  /// Adds a glow in the theme accent, for the active / selected card.
  final bool glow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final board = context.boardTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = tint ?? Colors.white;
    final edge = borderColor ?? (isDark ? Colors.white.withValues(alpha: 0.35) : context.accent.withValues(alpha: 0.55));
    final r = BorderRadius.circular(radius);
    Widget card = ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [base.withValues(alpha: 0.18), base.withValues(alpha: 0.07)]
                  : [base.withValues(alpha: 0.85), base.withValues(alpha: 0.55)],
            ),
            border: Border.all(color: edge, width: 1.4),
          ),
          child: child,
        ),
      ),
    );
    card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12), blurRadius: 20, offset: const Offset(0, 10)),
          if (glow) BoxShadow(color: board.accent.withValues(alpha: 0.55), blurRadius: 28, spreadRadius: 1),
        ],
      ),
      child: card,
    );
    if (margin != null) card = Padding(padding: margin!, child: card);
    if (onTap != null) card = BouncyTap(onTap: onTap, child: card);
    return card;
  }
}

/// Big, glossy, bouncy button. `primary` is a filled accent gradient;
/// otherwise a glass pill with an accent edge. Drop-in for ElevatedButton /
/// OutlinedButton (same `onPressed`, `child`, and `.icon(icon:, label:)`).
class GlassButton extends StatelessWidget {
  const GlassButton({super.key, required this.onPressed, required this.child, this.primary = true, this.expand = false, this.style});

  GlassButton.icon({super.key, required this.onPressed, required Widget icon, required Widget label, this.primary = true, this.expand = false, this.style})
      : child = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [icon, const SizedBox(width: 8), Flexible(child: label)],
        );

  final VoidCallback? onPressed;
  final Widget child;
  final bool primary;
  final bool expand;

  /// Ignored; accepted so Material `style:` arguments can stay in place.
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final board = context.boardTheme;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final enabled = onPressed != null;
    final accent = board.accent;
    final onAccent = ThemeData.estimateBrightnessForColor(accent) == Brightness.dark ? Colors.white : board.bgBottom;
    final fg = primary ? onAccent : (isDark ? Colors.white : context.accent);
    final textStyle = (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(
      color: fg,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.8,
      fontSize: 16,
    );
    final r = BorderRadius.circular(22);
    final pill = Container(
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: primary
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color.lerp(accent, Colors.white, 0.28)!, accent, board.accentDark],
                stops: const [0, 0.55, 1],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [Colors.white.withValues(alpha: 0.2), Colors.white.withValues(alpha: 0.06)]
                    : [Colors.white.withValues(alpha: 0.95), Colors.white.withValues(alpha: 0.65)],
              ),
        border: Border.all(color: primary ? Colors.white.withValues(alpha: 0.55) : context.accent.withValues(alpha: 0.8), width: 1.6),
        boxShadow: enabled
            ? [
                BoxShadow(color: (primary ? board.accentDark : Colors.black).withValues(alpha: primary ? 0.45 : 0.18), blurRadius: 16, offset: const Offset(0, 8)),
                if (primary) BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 24),
              ]
            : null,
      ),
      child: Stack(
        children: [
          // Glossy top highlight.
          Positioned(
            left: 10,
            right: 10,
            top: 4,
            height: 12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(colors: [Colors.white.withValues(alpha: primary ? 0.45 : 0.6), Colors.white.withValues(alpha: 0)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              ),
            ),
          ),
          Center(
            child: DefaultTextStyle.merge(
              style: textStyle,
              child: IconTheme.merge(data: IconThemeData(color: fg, size: 22), child: child),
            ),
          ),
        ],
      ),
    );
    final body = Opacity(opacity: enabled ? 1 : 0.55, child: ClipRRect(borderRadius: r, child: primary ? pill : BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10), child: pill)));
    final sized = expand ? SizedBox(width: double.infinity, child: body) : body;
    return Semantics(button: true, enabled: enabled, child: BouncyTap(onTap: onPressed, child: sized));
  }
}

/// Playful heading: thick outline + drop shadow + accent fill.
class OutlinedTitle extends StatelessWidget {
  const OutlinedTitle(this.text, {super.key, this.fontSize = 34, this.color, this.outline, this.letterSpacing = 1.5});

  final String text;
  final double fontSize;
  final Color? color;
  final Color? outline;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final board = context.boardTheme;
    final fill = color ?? board.accent;
    final edge = outline ?? board.bgBottom;
    final base = (theme.textTheme.displaySmall ?? const TextStyle()).copyWith(fontSize: fontSize, letterSpacing: letterSpacing, fontWeight: FontWeight.w700, height: 1.05);
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = fontSize * 0.16
              ..strokeJoin = StrokeJoin.round
              ..color = edge,
            shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 5))],
          ),
        ),
        Text(
          text,
          textAlign: TextAlign.center,
          style: base.copyWith(
            foreground: Paint()
              ..shader = LinearGradient(colors: [Color.lerp(fill, Colors.white, 0.45)!, fill], begin: Alignment.topCenter, end: Alignment.bottomCenter)
                  .createShader(const Rect.fromLTWH(0, 0, 400, 60)),
          ),
        ),
      ],
    );
  }
}
