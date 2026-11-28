import 'dart:math';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/data/portfolio_data.dart';
import '../widgets/app_button.dart';
import '../widgets/aurora_background.dart';
import '../widgets/gradient_text.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/ui_kit.dart';

class HeroSection extends StatelessWidget {
  final VoidCallback onViewWork;
  final VoidCallback onContact;
  final VoidCallback onScrollDown;

  const HeroSection({
    super.key,
    required this.onViewWork,
    required this.onContact,
    required this.onScrollDown,
  });

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 1000;
    final gutter = ResponsiveLayout.gutter(context);

    final content = _HeroContent(
      onViewWork: onViewWork,
      onContact: onContact,
      centered: !wide,
    );

    return AuroraBackground(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: max(screen.height, 640)),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: Breakpoints.contentMax,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    wide ? 140 : 112,
                    gutter,
                    wide ? 140 : 72,
                  ),
                  child: wide
                      ? Row(
                          children: [
                            Expanded(flex: 6, child: content),
                            const SizedBox(width: 40),
                            const Expanded(
                              flex: 5,
                              child: Center(child: _HeroVisual(size: 380)),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _HeroVisual(
                              size: min(screen.width * 0.55, 260),
                              showChips: screen.width >= 480,
                            ),
                            const SizedBox(height: 40),
                            content,
                          ],
                        ),
                ),
              ),
            ),
            if (wide)
              Positioned(
                bottom: 28,
                child: _ScrollIndicator(onTap: onScrollDown),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Copy, buttons, socials ───────────────────────────────────────────────────

class _HeroContent extends StatelessWidget {
  final VoidCallback onViewWork;
  final VoidCallback onContact;
  final bool centered;

  const _HeroContent({
    required this.onViewWork,
    required this.onContact,
    required this.centered,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final align = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.left;
    final wrapAlign = centered ? WrapAlignment.center : WrapAlignment.start;

    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _AvailableBadge()
            .animate()
            .fadeIn(delay: 200.ms, duration: 600.ms)
            .slideY(begin: 0.6, end: 0, curve: Curves.easeOutCubic),
        const SizedBox(height: 28),
        Text(
          "Hello, I'm",
          style: GoogleFonts.plusJakartaSans(
            fontSize: isMobile ? 18 : 22,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ).animate().fadeIn(delay: 300.ms, duration: 600.ms),
        const SizedBox(height: 6),
        AnimatedGradientText(
              PortfolioData.name,
              textAlign: textAlign,
              style: isMobile
                  ? AppTextStyles.heroNameMobile
                  : AppTextStyles.heroName,
            )
            .animate()
            .fadeIn(delay: 400.ms, duration: 900.ms)
            .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic)
            .blurXY(begin: 10, end: 0, duration: 900.ms),
        const SizedBox(height: 14),
        _RoleTypewriter(
          centered: centered,
        ).animate().fadeIn(delay: 650.ms, duration: 600.ms),
        const SizedBox(height: 24),
        ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Text(
                PortfolioData.heroIntro,
                textAlign: textAlign,
                style: AppTextStyles.body,
              ),
            )
            .animate()
            .fadeIn(delay: 800.ms, duration: 700.ms)
            .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic),
        const SizedBox(height: 40),
        Wrap(
              spacing: 14,
              runSpacing: 12,
              alignment: wrapAlign,
              children: [
                AppButton(
                  label: 'View My Work',
                  icon: Icons.arrow_forward_rounded,
                  onTap: onViewWork,
                ),
                AppButton(
                  label: "Let's Talk",
                  filled: false,
                  icon: Icons.north_east_rounded,
                  onTap: onContact,
                ),
              ],
            )
            .animate()
            .fadeIn(delay: 950.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
        const SizedBox(height: 44),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: wrapAlign,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'FIND ME ON',
              style: AppTextStyles.label.copyWith(fontSize: 11),
            ),
            Container(width: 28, height: 1, color: AppColors.cardBorderStrong),
            SocialIconButton(
              icon: FontAwesomeIcons.github,
              tooltip: 'GitHub',
              onTap: () => openUrl(PortfolioData.github),
            ),
            SocialIconButton(
              icon: FontAwesomeIcons.linkedinIn,
              tooltip: 'LinkedIn',
              onTap: () => openUrl(PortfolioData.linkedIn),
            ),
            SocialIconButton(
              icon: FontAwesomeIcons.envelope,
              tooltip: 'Email',
              onTap: () => openUrl('mailto:${PortfolioData.email}'),
            ),
          ],
        ).animate().fadeIn(delay: 1100.ms, duration: 600.ms),
      ],
    );
  }
}

class _AvailableBadge extends StatelessWidget {
  const _AvailableBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PulseDot(),
          const SizedBox(width: 10),
          Text(
            'Available for new opportunities',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleTypewriter extends StatelessWidget {
  final bool centered;
  const _RoleTypewriter({required this.centered});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final style = isMobile
        ? AppTextStyles.heroTaglineMobile
        : AppTextStyles.heroTagline;

    return SizedBox(
      height: isMobile ? 30 : 38,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: centered
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Text(
            '> ',
            style: style.copyWith(
              color: AppColors.accentSecondary,
              fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
            ),
          ),
          Flexible(
            child: AnimatedTextKit(
              repeatForever: true,
              pause: const Duration(milliseconds: 1400),
              animatedTexts: [
                for (final role in PortfolioData.heroRoles)
                  TypewriterAnimatedText(
                    role,
                    textStyle: style,
                    speed: const Duration(milliseconds: 70),
                    cursor: '▍',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Avatar with rotating ring + floating chips ───────────────────────────────

class _HeroVisual extends StatefulWidget {
  final double size;
  final bool showChips;

  const _HeroVisual({required this.size, this.showChips = true});

  @override
  State<_HeroVisual> createState() => _HeroVisualState();
}

class _HeroVisualState extends State<_HeroVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final boxW = widget.showChips ? s * 1.4 : s;
    final boxH = widget.showChips ? s * 1.18 : s;

    return SizedBox(
          width: boxW,
          height: boxH,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Soft glow.
              Container(
                width: s * 0.9,
                height: s * 0.9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.45),
                      blurRadius: s * 0.4,
                      spreadRadius: s * 0.02,
                    ),
                  ],
                ),
              ),
              // Rotating gradient ring.
              RotationTransition(
                turns: _spin,
                child: Container(
                  width: s,
                  height: s,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        AppColors.accent,
                        AppColors.accentSecondary,
                        AppColors.accentTertiary,
                        AppColors.accent,
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: s - 6,
                height: s - 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.background,
                ),
              ),
              ClipOval(
                child: Image.asset(
                  'assets/images/avatar.png',
                  width: s - 22,
                  height: s - 22,
                  fit: BoxFit.cover,
                  cacheWidth: 800,
                ),
              ),
              if (widget.showChips) ...[
                Positioned(
                  left: 0,
                  top: boxH * 0.06,
                  child: const _FloatingChip(
                    icon: Icons.flutter_dash,
                    title: 'Flutter',
                    subtitle: 'Mobile · Web · Desktop',
                    index: 0,
                  ),
                ),
                Positioned(
                  right: 0,
                  top: boxH * 0.30,
                  child: const _FloatingChip(
                    icon: FontAwesomeIcons.wandMagicSparkles,
                    title: 'AI Integration',
                    subtitle: 'Google AI · Sarvam AI',
                    index: 2,
                  ),
                ),
                Positioned(
                  left: 0,
                  top: boxH * 0.58,
                  child: const _FloatingChip(
                    icon: FontAwesomeIcons.nodeJs,
                    title: 'Node.js',
                    subtitle: 'REST APIs',
                    index: 1,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: boxH * 0.02,
                  child: const _FloatingChip(
                    icon: FontAwesomeIcons.robot,
                    title: 'AI-Driven Development',
                    subtitle: 'Claude Code · Cursor AI · Claude Design',
                    index: 3,
                  ),
                ),
              ],
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 450.ms, duration: 900.ms)
        .scaleXY(
          begin: 0.88,
          end: 1,
          curve: Curves.easeOutBack,
          duration: 1000.ms,
        );
  }
}

class _FloatingChip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int index;

  const _FloatingChip({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final isFa = icon.fontFamily?.startsWith('FontAwesome') ?? false;
    return Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorderStrong),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: isFa
                    ? FaIcon(icon, size: 15, color: Colors.white)
                    : Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(
          begin: -7,
          end: 7,
          duration: (2400 + index * 450).ms,
          curve: Curves.easeInOut,
        )
        .animate()
        .fadeIn(delay: (900 + index * 180).ms, duration: 600.ms)
        .scaleXY(begin: 0.8, end: 1, curve: Curves.easeOutBack);
  }
}

class _ScrollIndicator extends StatelessWidget {
  final VoidCallback onTap;
  const _ScrollIndicator({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 38,
              padding: const EdgeInsets.only(top: 7),
              alignment: Alignment.topCenter,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.textMuted.withValues(alpha: 0.7),
                  width: 1.5,
                ),
              ),
              child:
                  Container(
                        width: 3,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      )
                      .animate(onPlay: (c) => c.repeat())
                      .moveY(
                        begin: 0,
                        end: 12,
                        duration: 1400.ms,
                        curve: Curves.easeInOut,
                      )
                      .fadeOut(duration: 1400.ms, curve: Curves.easeIn),
            ),
            const SizedBox(height: 10),
            Text('SCROLL', style: AppTextStyles.label.copyWith(fontSize: 10)),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 1600.ms, duration: 800.ms);
  }
}
