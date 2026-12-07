import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Ring + seconds left until [deadline]. Ticks itself so the game state
/// does not have to change every second. Turns red in the last 5 seconds.
class TurnCountdown extends StatefulWidget {
  const TurnCountdown({super.key, required this.deadline, required this.totalSeconds, this.size = 44, this.compact = false});

  final DateTime? deadline;
  final int totalSeconds;
  final double size;

  /// Pill style with an icon instead of a ring (used in top bars).
  final bool compact;

  @override
  State<TurnCountdown> createState() => _TurnCountdownState();
}

class _TurnCountdownState extends State<TurnCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(TurnCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.deadline != widget.deadline) _sync();
  }

  void _sync() {
    _timer?.cancel();
    _timer = null;
    if (widget.deadline != null) {
      _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        setState(() {});
        if (_left <= 0) _timer?.cancel();
      });
    }
  }

  double get _left {
    final d = widget.deadline;
    if (d == null) return 0;
    final ms = d.difference(DateTime.now()).inMilliseconds;
    return ms <= 0 ? 0 : ms / 1000;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.deadline != null && widget.totalSeconds > 0;
    final left = _left;
    final seconds = left.ceil();
    final urgent = active && left <= 5;
    final color = urgent ? AppColors.sunset : context.accent;
    final progress = active ? (left / widget.totalSeconds).clamp(0.0, 1.0) : 0.0;

    if (widget.compact) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: color.withValues(alpha: active ? 0.18 : 0.06),
          border: Border.all(color: color.withValues(alpha: active ? 1 : 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.timer_rounded, size: 16, color: color),
            const SizedBox(width: 4),
            Text(active ? '${seconds}s' : '—', style: TextStyle(fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      );
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: active ? 1 : 0.35,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: CircularProgressIndicator(
                value: active ? progress : 1,
                strokeWidth: 4,
                strokeCap: StrokeCap.round,
                backgroundColor: color.withValues(alpha: 0.15),
                color: color,
              ),
            ),
            AnimatedScale(
              scale: urgent && seconds.isOdd ? 1.15 : 1,
              duration: const Duration(milliseconds: 200),
              child: Text(
                active ? '$seconds' : '—',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: widget.size * 0.34, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
