import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';

/// Endless, edge-faded ticker of technologies.
class TechMarquee extends StatefulWidget {
  final List<String> items;

  const TechMarquee({
    super.key,
    this.items = const [
      'Flutter',
      'Dart',
      'Node.js',
      'Express.js',
      'Python',
      'Django',
      'PostgreSQL',
      'Firebase',
      'AWS S3',
      'Riverpod',
      'Gemini AI',
      'Sarvam AI',
      'Google Maps',
      'WebSockets',
      'REST APIs',
      'Claude Code',
    ],
  });

  @override
  State<TechMarquee> createState() => _TechMarqueeState();
}

class _TechMarqueeState extends State<TechMarquee>
    with SingleTickerProviderStateMixin {
  final GlobalKey _setKey = GlobalKey();
  double _setWidth = 0;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 45),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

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

  void _measure() {
    final w = _setKey.currentContext?.size?.width ?? 0;
    if (mounted && w != _setWidth) setState(() => _setWidth = w);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _set({Key? key}) {
    return Row(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in widget.items) ...[
          Text(
            item,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
              letterSpacing: -0.2,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              '✦',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.accent.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      decoration: const BoxDecoration(
        color: AppColors.backgroundAlt,
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.divider),
        ),
      ),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (b) => const LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0, 0.12, 0.88, 1],
        ).createShader(b),
        child: ClipRect(
          child: OverflowBox(
            maxWidth: double.infinity,
            alignment: Alignment.centerLeft,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) => Transform.translate(
                offset: Offset(-_controller.value * _setWidth, 0),
                child: child,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [_set(key: _setKey), _set(), _set()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
