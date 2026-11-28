import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/data/portfolio_data.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/ui_kit.dart';

class FooterSection extends StatelessWidget {
  final VoidCallback onBackToTop;
  const FooterSection({super.key, required this.onBackToTop});

  @override
  Widget build(BuildContext context) {
    final socials = Wrap(
      spacing: 10,
      children: [
        SocialIconButton(
          icon: FontAwesomeIcons.github,
          tooltip: 'GitHub',
          size: 40,
          onTap: () => openUrl(PortfolioData.github),
        ),
        SocialIconButton(
          icon: FontAwesomeIcons.linkedinIn,
          tooltip: 'LinkedIn',
          size: 40,
          onTap: () => openUrl(PortfolioData.linkedIn),
        ),
        SocialIconButton(
          icon: FontAwesomeIcons.envelope,
          tooltip: 'Email',
          size: 40,
          onTap: () => openUrl('mailto:${PortfolioData.email}'),
        ),
      ],
    );

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BrandLogo(onTap: onBackToTop),
        const SizedBox(height: 12),
        Text(
          PortfolioData.tagline,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
        ),
      ],
    );

    final small = AppTextStyles.bodySmall.copyWith(
      color: AppColors.textMuted,
      fontSize: 13,
    );
    final copyright = Text(
      '© ${DateTime.now().year} ${PortfolioData.name}. All rights reserved.',
      style: small,
    );
    final builtWith = Text('Designed & built with Flutter', style: small);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.contentMax),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveLayout.gutter(context),
            ),
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth >= 720;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (wide)
                      Row(
                        children: [
                          Expanded(child: brand),
                          socials,
                        ],
                      )
                    else ...[
                      brand,
                      const SizedBox(height: 24),
                      socials,
                    ],
                    const SizedBox(height: 32),
                    Container(height: 1, color: AppColors.divider),
                    const SizedBox(height: 24),
                    if (wide)
                      Row(
                        children: [
                          Expanded(child: copyright),
                          builtWith,
                          const SizedBox(width: 24),
                          _BackToTopLink(onTap: onBackToTop),
                        ],
                      )
                    else ...[
                      copyright,
                      const SizedBox(height: 6),
                      builtWith,
                      const SizedBox(height: 16),
                      _BackToTopLink(onTap: onBackToTop),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _BackToTopLink extends StatefulWidget {
  final VoidCallback onTap;
  const _BackToTopLink({required this.onTap});

  @override
  State<_BackToTopLink> createState() => _BackToTopLinkState();
}

class _BackToTopLinkState extends State<_BackToTopLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _hovered ? AppColors.textPrimary : AppColors.accentLight;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Back to top',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            AnimatedSlide(
              offset: _hovered ? const Offset(0, -0.2) : Offset.zero,
              duration: const Duration(milliseconds: 200),
              child: Icon(Icons.arrow_upward_rounded, size: 16, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
