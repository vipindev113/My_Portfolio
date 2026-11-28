import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/data/portfolio_data.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/gradient_text.dart';
import '../widgets/hover_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/section_title.dart';
import '../widgets/ui_kit.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const SectionContainer(
      color: AppColors.backgroundAlt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            label: '04 — Projects',
            title: 'Featured Work',
            subtitle:
                'Selected professional work across mobile, web and AI '
                'integration.',
          ),
          _ProjectsGrid(),
        ],
      ),
    );
  }
}

class _ProjectsGrid extends StatelessWidget {
  const _ProjectsGrid();

  @override
  Widget build(BuildContext context) {
    final projects = PortfolioData.projects;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 1000 ? 3 : (w >= 640 ? 2 : 1);
        const gap = 20.0;
        final cardWidth = (w - gap * (cols - 1)) / cols;
        final fixedHeight = cols > 1;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < projects.length; i++)
              AnimatedFadeSlide(
                delay: Duration(milliseconds: 120 * (i % cols)),
                child: SizedBox(
                  width: cardWidth,
                  height: fixedHeight ? 420 : null,
                  child: _ProjectCard(
                    project: projects[i],
                    index: i,
                    fixedHeight: fixedHeight,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

IconData _iconForType(String type) {
  switch (type) {
    case 'AI Integration':
      return FontAwesomeIcons.wandMagicSparkles;
    case 'Web':
      return FontAwesomeIcons.globe;
    case 'Mobile & Web':
      return FontAwesomeIcons.laptopCode;
    default:
      return FontAwesomeIcons.mobileScreenButton;
  }
}

class _ProjectCard extends StatelessWidget {
  final Map<String, dynamic> project;
  final int index;
  final bool fixedHeight;

  const _ProjectCard({
    required this.project,
    required this.index,
    required this.fixedHeight,
  });

  @override
  Widget build(BuildContext context) {
    final tech = (project['tech'] as List).cast<String>();
    final type = project['type'] as String;
    final github = project['github'] as String;
    final demo = project['demo'] as String;
    final link = demo.isNotEmpty ? demo : github;
    final number = (index + 1).toString().padLeft(2, '0');
    final numberStyle = GoogleFonts.plusJakartaSans(
      fontSize: 40,
      fontWeight: FontWeight.w800,
      letterSpacing: -2,
      height: 1,
    );

    final description = Text(
      project['description'] as String,
      style: AppTextStyles.bodySmall,
      overflow: fixedHeight ? TextOverflow.fade : null,
    );

    return HoverCard(
      padding: const EdgeInsets.all(28),
      onTap: link.isEmpty ? null : () => openUrl(link),
      builder: (context, hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedRotation(
                turns: hovered ? -0.02 : 0,
                duration: const Duration(milliseconds: 300),
                child: AnimatedScale(
                  scale: hovered ? 1.08 : 1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutBack,
                  child: IconBox(icon: _iconForType(type), size: 48),
                ),
              ),
              const Spacer(),
              Stack(
                children: [
                  Text(
                    number,
                    style: numberStyle.copyWith(
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                  AnimatedOpacity(
                    opacity: hovered ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: GradientText(number, style: numberStyle),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          TagPill(label: type.toUpperCase(), color: AppColors.accentSecondary),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  project['title'] as String,
                  style: AppTextStyles.cardTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (link.isNotEmpty)
                AnimatedSlide(
                  offset: hovered ? const Offset(0.15, -0.15) : Offset.zero,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    Icons.arrow_outward_rounded,
                    size: 20,
                    color: hovered
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (fixedHeight) Expanded(child: description) else description,
          const SizedBox(height: 20),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final t in tech) TagPill(label: t)],
          ),
        ],
      ),
    );
  }
}
