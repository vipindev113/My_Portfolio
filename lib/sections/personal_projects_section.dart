import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/data/portfolio_data.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/app_button.dart';
import '../widgets/hover_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/section_title.dart';
import '../widgets/ui_kit.dart';

class PersonalProjectsSection extends StatelessWidget {
  const PersonalProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final projects = PortfolioData.personalProjects;

    return SectionContainer(
      color: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            label: '05 — Personal Projects',
            title: "Things I've Built",
            subtitle:
                'Independent products I designed and engineered end to end.',
          ),
          for (var i = 0; i < projects.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i < projects.length - 1 ? 32 : 0,
              ),
              child: AnimatedFadeSlide(
                child: _ShowcaseCard(
                  data: projects[i],
                  index: i,
                  reversed: i.isOdd,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShowcaseCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final int index;
  final bool reversed;

  const _ShowcaseCard({
    required this.data,
    required this.index,
    required this.reversed,
  });

  @override
  Widget build(BuildContext context) {
    final images = (data['images'] as List?)?.cast<String>() ?? const [];
    final isMobile = ResponsiveLayout.isMobile(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        final info = _ProjectInfo(data: data, index: index);

        Widget body;
        if (wide && images.isNotEmpty) {
          final visual = Expanded(
            flex: 5,
            child: _PhoneFan(images: images),
          );
          final text = Expanded(flex: 6, child: info);
          body = Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: reversed
                ? [visual, const SizedBox(width: 48), text]
                : [text, const SizedBox(width: 48), visual],
          );
        } else {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              info,
              if (images.isNotEmpty) ...[
                const SizedBox(height: 32),
                _PhoneStrip(images: images),
              ],
            ],
          );
        }

        return HoverCard(
          lift: 3,
          radius: 28,
          padding: EdgeInsets.all(wide ? 48 : (isMobile ? 22 : 32)),
          child: body,
        );
      },
    );
  }
}

class _ProjectInfo extends StatelessWidget {
  final Map<String, dynamic> data;
  final int index;

  const _ProjectInfo({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    final tech = (data['tech'] as List).cast<String>();
    final points = (data['points'] as List).cast<String>();
    final github = data['github'] as String? ?? '';
    final screenshots = data['screenshots'] as String? ?? '';
    final isMobile = ResponsiveLayout.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${(index + 1).toString().padLeft(2, '0')}  /  PERSONAL PROJECT',
          style: AppTextStyles.mono.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 14),
        Text(
          data['name'] as String,
          style: AppTextStyles.display.copyWith(fontSize: isMobile ? 28 : 36),
        ),
        const SizedBox(height: 6),
        Text(
          data['subtitle'] as String,
          style: AppTextStyles.cardSubtitle.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 18),
        Text(
          data['description'] as String,
          style: AppTextStyles.body.copyWith(fontSize: 15.5),
        ),
        const SizedBox(height: 20),
        ExpandableBullets(items: points, initialCount: 3),
        const SizedBox(height: 22),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final t in tech) TagPill(label: t)],
        ),
        if (github.isNotEmpty || screenshots.isNotEmpty) ...[
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (github.isNotEmpty)
                AppButton(
                  label: 'View Code',
                  leadingIcon: FontAwesomeIcons.github,
                  icon: Icons.arrow_outward_rounded,
                  compact: true,
                  onTap: () => openUrl(github),
                ),
              if (screenshots.isNotEmpty)
                AppButton(
                  label: 'All Screenshots',
                  leadingIcon: FontAwesomeIcons.images,
                  filled: false,
                  compact: true,
                  onTap: () => openUrl(screenshots),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

// ── Screenshots ──────────────────────────────────────────────────────────────

const double _shotAspect = 1419 / 2796;

void _openViewer(BuildContext context, List<String> images, int initial) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.85),
    builder: (ctx) => _ScreenshotViewer(images: images, initial: initial),
  );
}

class _ScreenshotViewer extends StatefulWidget {
  final List<String> images;
  final int initial;

  const _ScreenshotViewer({required this.images, required this.initial});

  @override
  State<_ScreenshotViewer> createState() => _ScreenshotViewerState();
}

class _ScreenshotViewerState extends State<_ScreenshotViewer> {
  late final PageController _pages = PageController(
    initialPage: widget.initial,
  );
  late int _index = widget.initial;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final next = (_index + delta).clamp(0, widget.images.length - 1);
    _pages.animateToPage(
      next,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _arrow(IconData icon, VoidCallback? onTap) => IconButton(
    onPressed: onTap,
    iconSize: 28,
    color: Colors.white,
    disabledColor: Colors.white24,
    icon: Icon(icon),
  );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            itemCount: widget.images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => InteractiveViewer(
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(widget.images[i]),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded, color: Colors.white),
            ),
          ),
          if (widget.images.length > 1) ...[
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Center(
                child: _arrow(
                  Icons.chevron_left_rounded,
                  _index > 0 ? () => _go(-1) : null,
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: Center(
                child: _arrow(
                  Icons.chevron_right_rounded,
                  _index < widget.images.length - 1 ? () => _go(1) : null,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  final String image;
  final double width;
  final VoidCallback onTap;

  const _Phone({required this.image, required this.width, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.zoomIn,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: width / _shotAspect,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1D29),
            borderRadius: BorderRadius.circular(width * 0.15),
            border: Border.all(color: AppColors.cardBorderStrong),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 30,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(width * 0.15 - 5),
            child: Image.asset(image, fit: BoxFit.cover, cacheWidth: 480),
          ),
        ),
      ),
    );
  }
}

/// Fanned stack of phone screenshots that spreads out on hover.
class _PhoneFan extends StatefulWidget {
  final List<String> images;
  const _PhoneFan({required this.images});

  @override
  State<_PhoneFan> createState() => _PhoneFanState();
}

class _PhoneFanState extends State<_PhoneFan> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    const phoneW = 170.0;
    const phoneH = phoneW / _shotAspect;
    const stageW = 480.0;
    const stageH = phoneH + 48;
    final n = widget.images.length;
    final mid = (n - 1) / 2;

    // Paint outer phones first so the centre one sits on top.
    final order = List.generate(n, (i) => i)
      ..sort((a, b) => (b - mid).abs().compareTo((a - mid).abs()));

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: stageW,
          height: stageH,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    width: _hovered ? 340 : 280,
                    height: _hovered ? 340 : 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(
                            alpha: _hovered ? 0.35 : 0.22,
                          ),
                          blurRadius: 120,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              for (final i in order)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  left:
                      (stageW - phoneW) / 2 +
                      (i - mid) * (_hovered ? 158 : 112),
                  top: (i - mid).abs() < 0.01 ? 0 : (_hovered ? 14 : 30),
                  child: AnimatedRotation(
                    duration: const Duration(milliseconds: 550),
                    curve: Curves.easeOutCubic,
                    turns: (i - mid) * (_hovered ? 0.008 : 0.025),
                    child: _Phone(
                      image: widget.images[i],
                      width: phoneW,
                      onTap: () => _openViewer(context, widget.images, i),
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

/// Swipeable row of phone screenshots for narrow screens.
class _PhoneStrip extends StatelessWidget {
  final List<String> images;
  const _PhoneStrip({required this.images});

  @override
  Widget build(BuildContext context) {
    const phoneW = 160.0;
    return SizedBox(
      height: phoneW / _shotAspect + 24,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: images.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (ctx, i) => _Phone(
          image: images[i],
          width: phoneW,
          onTap: () => _openViewer(ctx, images, i),
        ),
      ),
    );
  }
}
