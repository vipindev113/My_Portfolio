import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

bool _reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

bool _isOnScreen(VisibilityInfo info, double threshold) =>
    info.visibleFraction > threshold || info.visibleBounds.height > 120;

/// Fades, rises and gently scales [child] in the first time it scrolls into
/// view.
class AnimatedFadeSlide extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Offset slideFrom;
  final Duration duration;

  const AnimatedFadeSlide({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.slideFrom = const Offset(0, 0.08),
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  State<AnimatedFadeSlide> createState() => _AnimatedFadeSlideState();
}

class _AnimatedFadeSlideState extends State<AnimatedFadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutQuart,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: widget.slideFrom,
    end: Offset.zero,
  ).animate(_curve);
  late final Animation<double> _scale = Tween<double>(
    begin: 0.97,
    end: 1,
  ).animate(_curve);

  final Key _detectorKey = UniqueKey();
  bool _triggered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion(context)) {
      _triggered = true;
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    if (_triggered || !_isOnScreen(info, 0.08)) return;
    _triggered = true;
    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: _onVisibilityChanged,
      child: FadeTransition(
        opacity: _curve,
        child: SlideTransition(
          position: _slide,
          child: ScaleTransition(scale: _scale, child: widget.child),
        ),
      ),
    );
  }
}

/// Rebuilds with `visible == true` once the subtree first scrolls into view,
/// so callers can drive their own entrance animations.
class OnVisible extends StatefulWidget {
  final Widget Function(BuildContext context, bool visible) builder;
  final double threshold;

  const OnVisible({super.key, required this.builder, this.threshold = 0.15});

  @override
  State<OnVisible> createState() => _OnVisibleState();
}

class _OnVisibleState extends State<OnVisible> {
  final Key _detectorKey = UniqueKey();
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: (info) {
        if (_visible || !mounted || !_isOnScreen(info, widget.threshold)) {
          return;
        }
        setState(() => _visible = true);
      },
      child: widget.builder(context, _visible || _reduceMotion(context)),
    );
  }
}
