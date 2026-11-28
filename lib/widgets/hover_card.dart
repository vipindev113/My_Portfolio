import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Glass card that lifts on hover, lights a gradient border and paints a soft
/// spotlight that follows the cursor.
class HoverCard extends StatefulWidget {
  final Widget? child;
  final Widget Function(BuildContext context, bool hovered)? builder;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final bool highlighted;
  final Color glowColor;
  final double lift;
  final Color color;

  const HoverCard({
    super.key,
    this.child,
    this.builder,
    this.padding = const EdgeInsets.all(28),
    this.radius = 20,
    this.onTap,
    this.highlighted = false,
    this.glowColor = AppColors.accent,
    this.lift = 6,
    this.color = AppColors.surface,
  }) : assert(child != null || builder != null);

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovered = false;
  final ValueNotifier<Offset?> _pointer = ValueNotifier(null);

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = _hovered || widget.highlighted;
    final glow = widget.glowColor;

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) {
        _pointer.value = null;
        setState(() => _hovered = false);
      },
      onHover: (e) => _pointer.value = e.localPosition,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(
            0,
            _hovered ? -widget.lift : 0,
            0,
          ),
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: active
                  ? [
                      glow.withValues(alpha: 0.75),
                      AppColors.accentSecondary.withValues(alpha: 0.45),
                    ]
                  : const [AppColors.cardBorderStrong, AppColors.cardBorder],
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? glow.withValues(alpha: 0.22)
                    : Colors.black.withValues(alpha: 0.0),
                blurRadius: 48,
                spreadRadius: -8,
                offset: Offset(0, _hovered ? 24 : 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius - 1),
            child: ColoredBox(
              color: widget.color,
              child: CustomPaint(
                painter: _SpotlightPainter(_pointer, glow),
                child: Padding(
                  padding: widget.padding,
                  child: widget.builder?.call(context, _hovered) ??
                      widget.child!,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final ValueNotifier<Offset?> pointer;
  final Color color;

  _SpotlightPainter(this.pointer, this.color) : super(repaint: pointer);

  @override
  void paint(Canvas canvas, Size size) {
    final p = pointer.value;
    if (p == null) return;
    const r = 280.0;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: p, radius: r));
    canvas.drawCircle(p, r, paint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter old) =>
      old.color != color || old.pointer != pointer;
}
