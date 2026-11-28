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

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const SectionContainer(
      color: AppColors.backgroundAlt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            label: '02 — Skills',
            title: 'Technical Skills',
            subtitle:
                'The languages, frameworks and tools I use to design, build '
                'and ship production software.',
          ),
          _SkillsMasonry(),
        ],
      ),
    );
  }
}

/// Distributes cards into balanced columns (shortest column first).
class _SkillsMasonry extends StatelessWidget {
  const _SkillsMasonry();

  @override
  Widget build(BuildContext context) {
    final categories = PortfolioData.skillCategories;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 1000 ? 3 : (w >= 640 ? 2 : 1);
        const gap = 20.0;

        final columns = List.generate(cols, (_) => <int>[]);
        final heights = List.filled(cols, 0.0);
        for (var i = 0; i < categories.length; i++) {
          final skills = categories[i]['skills'] as List;
          final estimate = 100.0 + (skills.length / 2.5).ceil() * 42;
          var target = 0;
          for (var c = 1; c < cols; c++) {
            if (heights[c] < heights[target]) target = c;
          }
          columns[target].add(i);
          heights[target] += estimate;
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < cols; c++) ...[
              if (c > 0) const SizedBox(width: gap),
              Expanded(
                child: Column(
                  children: [
                    for (var r = 0; r < columns[c].length; r++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: gap),
                        child: AnimatedFadeSlide(
                          delay: Duration(milliseconds: 90 * c + 70 * r),
                          child: _SkillCard(category: categories[columns[c][r]]),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

IconData _iconFor(String key) {
  switch (key) {
    case 'mobile':
      return FontAwesomeIcons.mobileScreenButton;
    case 'server':
      return FontAwesomeIcons.server;
    case 'database':
      return FontAwesomeIcons.database;
    case 'plug':
      return FontAwesomeIcons.cloud;
    case 'tools':
      return FontAwesomeIcons.screwdriverWrench;
    case 'ai':
      return FontAwesomeIcons.wandMagicSparkles;
    case 'voice':
      return FontAwesomeIcons.microphoneLines;
    case 'lock':
      return FontAwesomeIcons.shieldHalved;
    case 'barcode':
      return FontAwesomeIcons.barcode;
    case 'branch':
      return FontAwesomeIcons.codeBranch;
    case 'person':
      return FontAwesomeIcons.users;
    default:
      return FontAwesomeIcons.code;
  }
}

class _SkillCard extends StatelessWidget {
  final Map<String, dynamic> category;
  const _SkillCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final skills = (category['skills'] as List).cast<String>();

    return HoverCard(
      padding: const EdgeInsets.all(24),
      lift: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBox(icon: _iconFor(category['icon'] as String), size: 42),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  category['category'] as String,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 16.5),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                skills.length.toString().padLeft(2, '0'),
                style: AppTextStyles.label,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final s in skills) _SkillChip(label: s)],
          ),
        ],
      ),
    );
  }
}

class _SkillChip extends StatefulWidget {
  final String label;
  const _SkillChip({required this.label});

  @override
  State<_SkillChip> createState() => _SkillChipState();
}

class _SkillChipState extends State<_SkillChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: _hovered
              ? AppColors.accent.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _hovered
                ? AppColors.accentLight.withValues(alpha: 0.6)
                : AppColors.cardBorder,
          ),
        ),
        child: Text(
          widget.label,
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: 13,
            height: 1.3,
            fontWeight: FontWeight.w500,
            color: _hovered ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
