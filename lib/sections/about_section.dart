import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/data/portfolio_data.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/hover_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/section_title.dart';
import '../widgets/ui_kit.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      color: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(label: '01 — About', title: 'About Me'),
          LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 900
                ? const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: _AboutText()),
                      SizedBox(width: 64),
                      Expanded(flex: 5, child: _StatsGrid()),
                    ],
                  )
                : const Column(
                    children: [
                      _AboutText(),
                      SizedBox(height: 48),
                      _StatsGrid(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AboutText extends StatelessWidget {
  const _AboutText();

  @override
  Widget build(BuildContext context) {
    return AnimatedFadeSlide(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            PortfolioData.summary,
            style: AppTextStyles.body.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 36),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _InfoChip(
                icon: FontAwesomeIcons.envelope,
                label: PortfolioData.email,
                onTap: () => openUrl('mailto:${PortfolioData.email}'),
              ),
              _InfoChip(
                icon: FontAwesomeIcons.phone,
                label: PortfolioData.phone,
                onTap: () => openUrl(
                  'tel:${PortfolioData.phone.replaceAll(' ', '')}',
                ),
              ),
              const _InfoChip(
                icon: FontAwesomeIcons.locationDot,
                label: PortfolioData.location,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _InfoChip({required this.icon, required this.label, this.onTap});

  @override
  State<_InfoChip> createState() => _InfoChipState();
}

class _InfoChipState extends State<_InfoChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final lit = _hovered && widget.onTap != null;
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            color: lit
                ? AppColors.accent.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: lit
                  ? AppColors.accentLight.withValues(alpha: 0.5)
                  : AppColors.cardBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(widget.icon, size: 13, color: AppColors.accentSecondary),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  widget.label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: lit ? AppColors.textPrimary : AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid();

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final stats = PortfolioData.stats;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: isMobile ? 150 : 168,
      ),
      itemCount: stats.length,
      itemBuilder: (_, i) => AnimatedFadeSlide(
        delay: Duration(milliseconds: 120 * i),
        child: HoverCard(
          padding: EdgeInsets.all(isMobile ? 20 : 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CountUp(
                value: stats[i]['value']!,
                style: AppTextStyles.display.copyWith(
                  fontSize: isMobile ? 36 : 46,
                  letterSpacing: -1.5,
                  height: 1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                stats[i]['label']!,
                style: AppTextStyles.bodySmall.copyWith(height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
