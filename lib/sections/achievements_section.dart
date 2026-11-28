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

class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final education = _Group(
      title: 'Education',
      icon: FontAwesomeIcons.graduationCap,
      children: [
        for (final e in PortfolioData.education)
          _Entry(
            icon: FontAwesomeIcons.graduationCap,
            title: e['degree']!,
            subtitle: e['institution']!,
            tags: [
              TagPill(label: e['year']!, color: AppColors.textSecondary),
              TagPill(label: 'Score ${e['score']}', color: AppColors.success),
            ],
          ),
      ],
    );

    final achievements = _Group(
      title: 'Certifications & Roles',
      icon: FontAwesomeIcons.award,
      children: [
        for (final a in PortfolioData.achievements)
          _Entry(
            icon: a['icon'] == 'certificate'
                ? FontAwesomeIcons.certificate
                : FontAwesomeIcons.trophy,
            color: AppColors.accentSecondary,
            title: a['title']!,
            subtitle: a['org']!,
            tags: [TagPill(label: a['year']!, color: AppColors.textSecondary)],
          ),
      ],
    );

    return SectionContainer(
      color: AppColors.backgroundAlt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            label: '06 — Background',
            title: 'Education & Achievements',
          ),
          LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 800
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: education),
                      const SizedBox(width: 24),
                      Expanded(child: achievements),
                    ],
                  )
                : Column(
                    children: [
                      education,
                      const SizedBox(height: 40),
                      achievements,
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _Group({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            FaIcon(icon, size: 13, color: AppColors.accentSecondary),
            const SizedBox(width: 10),
            Text(
              title.toUpperCase(),
              style: AppTextStyles.label.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < children.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AnimatedFadeSlide(
              delay: Duration(milliseconds: 120 * i),
              child: children[i],
            ),
          ),
      ],
    );
  }
}

class _Entry extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final List<Widget> tags;

  const _Entry({
    required this.icon,
    this.color = AppColors.accent,
    required this.title,
    required this.subtitle,
    required this.tags,
  });

  @override
  Widget build(BuildContext context) {
    return HoverCard(
      padding: const EdgeInsets.all(24),
      lift: 4,
      glowColor: color,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBox(icon: icon, color: color, size: 48),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 16.5),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: tags),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
