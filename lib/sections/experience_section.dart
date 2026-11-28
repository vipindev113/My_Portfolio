import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/data/portfolio_data.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/hover_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/section_title.dart';
import '../widgets/ui_kit.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const SectionContainer(
      color: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            label: '03 — Experience',
            title: 'Work Experience',
            subtitle:
                'Building software across research, academia and industry.',
          ),
          _Timeline(),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline();

  static const double _metaWidth = 224;
  static const double _railWidth = 56;
  static const double _mobileRail = 28;

  @override
  Widget build(BuildContext context) {
    final items = PortfolioData.experience;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 860;
        final lineLeft = wide
            ? _metaWidth + _railWidth / 2 - 1
            : _mobileRail / 2 - 1;

        return OnVisible(
          threshold: 0.05,
          builder: (context, visible) => Stack(
            children: [
              // Rail that draws itself downward on reveal.
              Positioned(
                left: lineLeft,
                top: 12,
                bottom: 12,
                width: 2,
                child:
                    Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(1),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.accent,
                                AppColors.accentSecondary.withValues(
                                  alpha: 0.6,
                                ),
                                AppColors.cardBorder,
                              ],
                            ),
                          ),
                        )
                        .animate(target: visible ? 1 : 0)
                        .scaleY(
                          begin: 0,
                          end: 1,
                          alignment: Alignment.topCenter,
                          duration: 1600.ms,
                          curve: Curves.easeInOutCubic,
                        ),
              ),
              Column(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i < items.length - 1 ? 28 : 0,
                      ),
                      child: AnimatedFadeSlide(
                        delay: Duration(milliseconds: 180 * i),
                        slideFrom: const Offset(0.04, 0),
                        child: wide
                            ? _WideItem(data: items[i])
                            : _NarrowItem(data: items[i]),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WideItem extends StatelessWidget {
  final Map<String, dynamic> data;
  const _WideItem({required this.data});

  @override
  Widget build(BuildContext context) {
    final isCurrent = data['current'] as bool;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _Timeline._metaWidth,
          child: Padding(
            padding: const EdgeInsets.only(top: 26, right: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  data['period'] as String,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.mono.copyWith(
                    fontSize: 12,
                    color: isCurrent
                        ? AppColors.accentSecondary
                        : AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.locationDot,
                      size: 11,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      data['location'] as String,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: _Timeline._railWidth,
          child: Padding(
            padding: const EdgeInsets.only(top: 28),
            child: Center(child: _Dot(current: isCurrent)),
          ),
        ),
        Expanded(child: _ExperienceCard(data: data, showMeta: false)),
      ],
    );
  }
}

class _NarrowItem extends StatelessWidget {
  final Map<String, dynamic> data;
  const _NarrowItem({required this.data});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _Timeline._mobileRail,
          child: Padding(
            padding: const EdgeInsets.only(top: 28),
            child: Center(child: _Dot(current: data['current'] as bool)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: _ExperienceCard(data: data, showMeta: true)),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  final bool current;
  const _Dot({required this.current});

  @override
  Widget build(BuildContext context) {
    if (!current) {
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.background,
          border: Border.all(color: AppColors.textMuted, width: 2),
        ),
      );
    }
    return SizedBox(
      width: 16,
      height: 16,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.5),
                ),
              )
              .animate(onPlay: (c) => c.repeat())
              .scaleXY(begin: 1, end: 2.4, duration: 1800.ms)
              .fadeOut(duration: 1800.ms, curve: Curves.easeOut),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.brandGradient,
              border: Border.all(color: AppColors.background, width: 3),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExperienceCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool showMeta;

  const _ExperienceCard({required this.data, required this.showMeta});

  @override
  Widget build(BuildContext context) {
    final isCurrent = data['current'] as bool;
    final responsibilities = (data['responsibilities'] as List).cast<String>();
    final isMobile = ResponsiveLayout.isMobile(context);

    return HoverCard(
      highlighted: isCurrent,
      lift: 4,
      padding: EdgeInsets.all(isMobile ? 22 : 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                data['role'] as String,
                style: AppTextStyles.cardTitle.copyWith(fontSize: 20),
              ),
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PulseDot(size: 6),
                      const SizedBox(width: 8),
                      Text(
                        'CURRENT',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.success,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            data['company'] as String,
            style: AppTextStyles.cardSubtitle.copyWith(fontSize: 15),
          ),
          if (showMeta) ...[
            const SizedBox(height: 6),
            Text(
              '${data['period']} · ${data['location']}',
              style: AppTextStyles.label.copyWith(fontSize: 11.5),
            ),
          ],
          const SizedBox(height: 18),
          Container(height: 1, color: AppColors.divider),
          const SizedBox(height: 18),
          ExpandableBullets(items: responsibilities),
        ],
      ),
    );
  }
}
