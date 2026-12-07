import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'ambient_layer.dart';

/// Gradient background + ambient particles for the current theme. Wrap a
/// screen's body in it.
class ThemedBackground extends StatelessWidget {
  const ThemedBackground({super.key, required this.child, this.particles = true, this.intensity = 1.0});

  final Widget child;
  final bool particles;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    final game = GameTheme.of(context);
    final brightness = Theme.of(context).brightness;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: game.board.background(brightness)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (particles) AmbientLayer(kind: game.board.particle, intensity: intensity),
          child,
        ],
      ),
    );
  }
}

/// A frosted panel used for cards and side panels.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 22, this.borderColor});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final game = GameTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: (isDark ? Colors.white : Colors.white).withValues(alpha: isDark ? 0.08 : 0.55),
        border: Border.all(color: borderColor ?? game.board.accent.withValues(alpha: 0.45), width: 1.2),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: child,
    );
  }
}
