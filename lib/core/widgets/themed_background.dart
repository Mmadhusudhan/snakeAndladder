import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'ambient_layer.dart';
import 'game_ui.dart';

/// Gradient background + ambient particles for the current theme. Wrap a
/// screen's body in it.
class ThemedBackground extends StatelessWidget {
  const ThemedBackground({super.key, required this.child, this.particles = true, this.intensity = 1.0});

  final Widget child;
  final bool particles;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    final board = context.boardTheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: board.background(brightness)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Soft colour blobs give the glass something to blur.
          Positioned(top: -80, left: -60, child: _Blob(color: board.secondary.withValues(alpha: isDark ? 0.35 : 0.45), size: 320)),
          Positioned(bottom: -120, right: -80, child: _Blob(color: board.accent.withValues(alpha: isDark ? 0.25 : 0.35), size: 380)),
          if (particles) AmbientLayer(kind: board.particle, intensity: intensity, color: isDark ? null : board.accentDark.withValues(alpha: 0.7)),
          child,
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)])),
        ),
      );
}

/// Kept for existing callers; a [GlassCard] with panel defaults.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 22, this.borderColor});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) => GlassCard(padding: padding, radius: radius, borderColor: borderColor, child: child);
}
