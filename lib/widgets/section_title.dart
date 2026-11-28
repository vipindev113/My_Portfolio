import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import 'animated_fade_slide.dart';
import 'responsive_layout.dart';

/// Eyebrow label + large title (+ optional subtitle), revealed on scroll.
class SectionTitle extends StatelessWidget {
  final String label;
  final String title;
  final String? subtitle;

  const SectionTitle({
    super.key,
    required this.label,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return OnVisible(
      builder: (context, visible) {
        final target = visible ? 1.0 : 0.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                      width: 32,
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    )
                    .animate(target: target)
                    .scaleX(
                      begin: 0,
                      end: 1,
                      alignment: Alignment.centerLeft,
                      duration: 700.ms,
                      curve: Curves.easeOutCubic,
                    ),
                const SizedBox(width: 12),
                Text(label.toUpperCase(), style: AppTextStyles.mono)
                    .animate(target: target)
                    .fadeIn(delay: 150.ms, duration: 600.ms)
                    .slideX(begin: -0.15, end: 0, curve: Curves.easeOutCubic),
              ],
            ),
            const SizedBox(height: 18),
            Text(
                  title,
                  style: isMobile
                      ? AppTextStyles.sectionTitleMobile
                      : AppTextStyles.sectionTitle,
                )
                .animate(target: target)
                .fadeIn(delay: 200.ms, duration: 800.ms)
                .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
            if (subtitle != null) ...[
              const SizedBox(height: 16),
              ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Text(subtitle!, style: AppTextStyles.body),
                  )
                  .animate(target: target)
                  .fadeIn(delay: 350.ms, duration: 800.ms)
                  .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
            ],
            SizedBox(height: isMobile ? 44 : 64),
          ],
        );
      },
    );
  }
}
