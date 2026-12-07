import 'package:material_ui/material_ui.dart';

/// Screen size classes shared by every layout decision.
enum ScreenSize { compact, medium, expanded }

class Responsive {
  Responsive._();

  static const double mediumMin = 600;
  static const double expandedMin = 1024;

  static ScreenSize of(BuildContext context) => fromWidth(MediaQuery.sizeOf(context).width);

  static ScreenSize fromWidth(double width) {
    if (width >= expandedMin) return ScreenSize.expanded;
    if (width >= mediumMin) return ScreenSize.medium;
    return ScreenSize.compact;
  }

  static bool isCompact(BuildContext context) => of(context) == ScreenSize.compact;
  static bool isWide(BuildContext context) => of(context) != ScreenSize.compact;

  /// Side padding that grows with the screen.
  static double gutter(BuildContext context) => switch (of(context)) {
        ScreenSize.compact => 16,
        ScreenSize.medium => 28,
        ScreenSize.expanded => 40,
      };
}

/// Centres content and caps its width per size class, so forms and lists
/// stay readable on tablets and the web instead of stretching edge to edge.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 520, this.wideMaxWidth});

  final Widget child;
  final double maxWidth;

  /// Width cap on medium/expanded screens (defaults to 1.3 × [maxWidth]).
  final double? wideMaxWidth;

  @override
  Widget build(BuildContext context) {
    final wide = Responsive.isWide(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? (wideMaxWidth ?? maxWidth * 1.3) : maxWidth),
        child: child,
      ),
    );
  }
}
