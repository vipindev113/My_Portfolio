import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:web/web.dart' as web;
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/data/portfolio_data.dart';
import 'app_button.dart';
import 'responsive_layout.dart';
import 'ui_kit.dart';

/// Below this width the inline links collapse into a menu.
const double _kCollapseWidth = 1100;

class NavBar extends StatefulWidget {
  final ScrollController scrollController;
  final List<GlobalKey> sectionKeys;
  final VoidCallback onLogoTap;

  const NavBar({
    super.key,
    required this.scrollController,
    required this.sectionKeys,
    required this.onLogoTap,
  });

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  static const List<String> _navItems = [
    'About',
    'Skills',
    'Experience',
    'Projects',
    'Personal',
    'Contact',
  ];

  bool _scrolled = false;
  int _active = -1;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final scrolled = widget.scrollController.offset > 24;

    // The active section is the last one whose top has passed under the nav.
    var active = -1;
    for (var i = 0; i < widget.sectionKeys.length; i++) {
      final box = widget.sectionKeys[i].currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= 160) active = i;
    }

    if (scrolled != _scrolled || active != _active) {
      setState(() {
        _scrolled = scrolled;
        _active = active;
      });
    }
  }

  void _scrollToSection(int index) {
    final ctx = widget.sectionKeys[index].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
    );
  }

  void _downloadResume() {
    (web.document.createElement('a') as web.HTMLAnchorElement)
      ..href = 'Vipindev_P_Resume.pdf'
      ..download = 'Vipindev_P_Resume.pdf'
      ..click();
  }

  void _openMenu() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close menu',
      barrierColor: Colors.black.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, _, _) => _MobileMenu(
        items: _navItems,
        active: _active,
        onSelect: (i) {
          Navigator.of(ctx).pop();
          _scrollToSection(i);
        },
        onResume: _downloadResume,
      ),
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, -0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < _kCollapseWidth;
    final gutter = ResponsiveLayout.gutter(context);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: compact ? 64 : 76,
          decoration: BoxDecoration(
            color: _scrolled ? AppColors.navBackground : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: _scrolled ? AppColors.divider : Colors.transparent,
              ),
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Breakpoints.contentMax,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: gutter),
                    child: Row(
                      children: [
                        BrandLogo(onTap: widget.onLogoTap),
                        const Spacer(),
                        if (!compact) ...[
                          for (var i = 0; i < _navItems.length; i++)
                            _NavLink(
                              label: _navItems[i],
                              active: i == _active,
                              onTap: () => _scrollToSection(i),
                            ),
                          const SizedBox(width: 16),
                          SocialIconButton(
                            icon: FontAwesomeIcons.github,
                            tooltip: 'GitHub',
                            size: 38,
                            onTap: () => openUrl(PortfolioData.github),
                          ),
                          const SizedBox(width: 8),
                          SocialIconButton(
                            icon: FontAwesomeIcons.linkedinIn,
                            tooltip: 'LinkedIn',
                            size: 38,
                            onTap: () => openUrl(PortfolioData.linkedIn),
                          ),
                          const SizedBox(width: 16),
                        ],
                        AppButton(
                          label: 'Resume',
                          leadingIcon: Icons.download_rounded,
                          compact: true,
                          onTap: _downloadResume,
                        ),
                        if (compact) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Menu',
                            onPressed: _openMenu,
                            icon: const Icon(
                              Icons.menu_rounded,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _ScrollProgress(controller: widget.scrollController),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final lit = widget.active || _hovered;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: widget.active
                ? Colors.white.withValues(alpha: 0.07)
                : (_hovered
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.transparent),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: widget.active ? AppColors.cardBorder : Colors.transparent,
            ),
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: AppTextStyles.navItem.copyWith(
              color: lit ? AppColors.textPrimary : AppColors.textSecondary,
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}

class _ScrollProgress extends StatelessWidget {
  final ScrollController controller;
  const _ScrollProgress({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        var progress = 0.0;
        if (controller.hasClients) {
          final pos = controller.position;
          if (pos.hasContentDimensions && pos.maxScrollExtent > 0) {
            progress = (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
          }
        }
        return SizedBox(
          height: 2,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: progress,
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.brandGradient),
                child: SizedBox.expand(),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MobileMenu extends StatelessWidget {
  final List<String> items;
  final int active;
  final void Function(int) onSelect;
  final VoidCallback onResume;

  const _MobileMenu({
    required this.items,
    required this.active,
    required this.onSelect,
    required this.onResume,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 520),
                  padding: const EdgeInsets.fromLTRB(24, 16, 16, 24),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.cardBorderStrong),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const BrandLogo(),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      for (var i = 0; i < items.length; i++)
                        _MenuItem(
                              index: i,
                              label: items[i],
                              active: i == active,
                              onTap: () => onSelect(i),
                            )
                            .animate()
                            .fadeIn(delay: (60 * i + 80).ms, duration: 350.ms)
                            .slideX(
                              begin: 0.08,
                              end: 0,
                              curve: Curves.easeOutCubic,
                            ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AppButton(
                            label: 'Download Resume',
                            leadingIcon: Icons.download_rounded,
                            compact: true,
                            onTap: onResume,
                          ),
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
                        ],
                      ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final int index;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _MenuItem({
    required this.index,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: Text(
                '0${index + 1}',
                style: AppTextStyles.mono.copyWith(fontSize: 12),
              ),
            ),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  color: active ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_outward_rounded,
              size: 18,
              color: active ? AppColors.accentLight : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating button that appears after scrolling down.
class BackToTopButton extends StatefulWidget {
  final ScrollController controller;
  final VoidCallback onTap;

  const BackToTopButton({
    super.key,
    required this.controller,
    required this.onTap,
  });

  @override
  State<BackToTopButton> createState() => _BackToTopButtonState();
}

class _BackToTopButtonState extends State<BackToTopButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final show =
            widget.controller.hasClients && widget.controller.offset > 700;
        return IgnorePointer(
          ignoring: !show,
          child: AnimatedOpacity(
            opacity: show ? 1 : 0,
            duration: const Duration(milliseconds: 250),
            child: AnimatedScale(
              scale: show ? 1 : 0.6,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              child: Tooltip(
                message: 'Back to top',
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => setState(() => _hovered = true),
                  onExit: (_) => setState(() => _hovered = false),
                  child: GestureDetector(
                    onTap: widget.onTap,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 48,
                      height: 48,
                      transform: Matrix4.translationValues(
                        0,
                        _hovered ? -4 : 0,
                        0,
                      ),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.buttonGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(
                              alpha: _hovered ? 0.55 : 0.35,
                            ),
                            blurRadius: _hovered ? 28 : 18,
                            spreadRadius: -4,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
