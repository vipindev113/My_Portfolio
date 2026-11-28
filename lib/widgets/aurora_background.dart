import 'dart:math';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Slowly drifting aurora glows over a faint grid, plus a soft spotlight that
/// follows the cursor. Fades into the page background at the bottom.
class AuroraBackground extends StatefulWidget {
  final Widget child;
  const AuroraBackground({super.key, required this.child});

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  );
  final ValueNotifier<Offset?> _pointer = ValueNotifier(null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (e) => _pointer.value = e.localPosition,
      onExit: (_) => _pointer.value = null,
      child: CustomPaint(
        painter: _AuroraPainter(_controller, _pointer),
        child: widget.child,
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  final Animation<double> anim;
  final ValueNotifier<Offset?> pointer;

  _AuroraPainter(this.anim, this.pointer)
    : super(repaint: Listenable.merge([anim, pointer]));

  void _glow(Canvas canvas, Offset c, double r, Color color) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim.value * 2 * pi;
    final m = max(w, h);

    // Faint grid.
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    const step = 64.0;
    for (double x = 0; x <= w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), grid);
    }
    for (double y = 0; y <= h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }

    // Drifting glows (integer frequencies keep the loop seamless).
    _glow(
      canvas,
      Offset(w * (0.18 + 0.06 * sin(t)), h * (0.28 + 0.08 * cos(t))),
      m * 0.42,
      AppColors.accent.withValues(alpha: 0.30),
    );
    _glow(
      canvas,
      Offset(w * (0.84 + 0.05 * cos(t)), h * (0.26 + 0.07 * sin(2 * t))),
      m * 0.34,
      AppColors.accentSecondary.withValues(alpha: 0.18),
    );
    _glow(
      canvas,
      Offset(w * (0.55 + 0.08 * sin(t + 1.5)), h * (0.80 + 0.05 * cos(2 * t))),
      m * 0.30,
      AppColors.accentTertiary.withValues(alpha: 0.12),
    );

    final p = pointer.value;
    if (p != null) {
      _glow(canvas, p, 360, AppColors.accent.withValues(alpha: 0.12));
    }

    // Blend into the next section.
    final fade = Rect.fromLTWH(0, h * 0.6, w, h * 0.4);
    canvas.drawRect(
      fade,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background.withValues(alpha: 0),
            AppColors.background,
          ],
        ).createShader(fade),
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter old) =>
      old.anim != anim || old.pointer != pointer;
}
