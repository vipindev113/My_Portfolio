import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/data/portfolio_data.dart';
import 'animated_fade_slide.dart';
import 'gradient_text.dart';

Future<void> openUrl(String url) async {
  if (url.isEmpty) return;
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}

/// Rounded, gradient-tinted square holding an icon.
class IconBox extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;

  const IconBox({
    super.key,
    required this.icon,
    this.size = 44,
    this.color = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.22),
            AppColors.accentSecondary.withValues(alpha: 0.10),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: FaIcon(
        icon,
        size: size * 0.38,
        color: Color.lerp(color, Colors.white, 0.35),
      ),
    );
  }
}

/// Small pill used for tech tags, years and scores.
class TagPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool mono;

  const TagPill({
    super.key,
    required this.label,
    this.color = AppColors.accentLight,
    this.mono = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Text(
        label,
        style: mono
            ? AppTextStyles.label.copyWith(
                color: color,
                fontSize: 11.5,
                letterSpacing: 0.2,
              )
            : AppTextStyles.bodySmall.copyWith(
                color: color,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
      ),
    );
  }
}

/// Green dot with an expanding ring, for "live" / "current" states.
class PulseDot extends StatelessWidget {
  final Color color;
  final double size;
  const PulseDot({super.key, this.color = AppColors.success, this.size = 8});

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
              )
              .animate(onPlay: (c) => c.repeat())
              .scaleXY(begin: 1, end: 2.8, duration: 1600.ms)
              .fadeOut(duration: 1600.ms, curve: Curves.easeOut),
          dot,
        ],
      ),
    );
  }
}

/// Circular glass icon link with hover lift + gradient ring.
class SocialIconButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  const SocialIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 44,
  });

  @override
  State<SocialIconButton> createState() => _SocialIconButtonState();
}

class _SocialIconButtonState extends State<SocialIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            width: widget.size,
            height: widget.size,
            transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _hovered
                  ? AppColors.accent.withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: 0.04),
              border: Border.all(
                color: _hovered
                    ? AppColors.accentLight.withValues(alpha: 0.6)
                    : AppColors.cardBorderStrong,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(
                    alpha: _hovered ? 0.35 : 0,
                  ),
                  blurRadius: 20,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: FaIcon(
              widget.icon,
              size: widget.size * 0.38,
              color: _hovered ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bullet list that shows the first [initialCount] items with an animated
/// "show more" toggle.
class ExpandableBullets extends StatefulWidget {
  final List<String> items;
  final int initialCount;
  final TextStyle? style;

  const ExpandableBullets({
    super.key,
    required this.items,
    this.initialCount = 4,
    this.style,
  });

  @override
  State<ExpandableBullets> createState() => _ExpandableBulletsState();
}

class _ExpandableBulletsState extends State<ExpandableBullets> {
  bool _expanded = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final canExpand = items.length > widget.initialCount;
    final shown = _expanded || !canExpand
        ? items
        : items.take(widget.initialCount).toList();
    final style =
        widget.style ?? AppTextStyles.bodySmall.copyWith(fontSize: 14.5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 9),
                        child: Transform.rotate(
                          angle: pi / 4,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              gradient: AppColors.brandGradient,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Text(item, style: style)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (canExpand)
          MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _expanded
                          ? 'Show less'
                          : 'Show ${items.length - widget.initialCount} more',
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: _hovered
                            ? AppColors.textPrimary
                            : AppColors.accentLight,
                      ),
                    ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: _hovered
                            ? AppColors.textPrimary
                            : AppColors.accentLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Animated number that counts up from zero when scrolled into view.
/// Accepts values such as "2.5", "5+" or "20+".
class CountUp extends StatelessWidget {
  final String value;
  final TextStyle style;

  const CountUp({super.key, required this.value, required this.style});

  @override
  Widget build(BuildContext context) {
    final match = RegExp(r'^(\d+(?:\.\d+)?)(.*)$').firstMatch(value);
    if (match == null) return GradientText(value, style: style);

    final number = match.group(1)!;
    final suffix = match.group(2)!;
    final target = double.parse(number);
    final decimals = number.contains('.') ? number.split('.')[1].length : 0;

    return OnVisible(
      builder: (context, visible) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: visible ? target : 0),
        duration: const Duration(milliseconds: 1800),
        curve: Curves.easeOutExpo,
        builder: (context, v, _) =>
            GradientText('${v.toStringAsFixed(decimals)}$suffix', style: style),
      ),
    );
  }
}

/// Gradient "VP" monogram + name.
class BrandLogo extends StatelessWidget {
  final VoidCallback? onTap;
  final bool showName;

  const BrandLogo({super.key, this.onTap, this.showName = true});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.35),
                    blurRadius: 16,
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: Text(
                'VP',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (showName) ...[
              const SizedBox(width: 12),
              Text(
                PortfolioData.name,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
