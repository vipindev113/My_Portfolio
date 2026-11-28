import 'package:flutter/material.dart';

/// Breakpoints matching common device sizes.
class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 1024;
  static const double desktop = 1440;

  /// Widest the page content is allowed to grow (gutters included).
  static const double contentMax = 1280;
}

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  static bool isMobile(BuildContext ctx) =>
      MediaQuery.sizeOf(ctx).width < Breakpoints.mobile;

  static bool isTablet(BuildContext ctx) =>
      MediaQuery.sizeOf(ctx).width >= Breakpoints.mobile &&
      MediaQuery.sizeOf(ctx).width < Breakpoints.tablet;

  static bool isDesktop(BuildContext ctx) =>
      MediaQuery.sizeOf(ctx).width >= Breakpoints.tablet;

  /// Horizontal page gutter for the current width.
  static double gutter(BuildContext ctx) {
    final w = MediaQuery.sizeOf(ctx).width;
    if (w < Breakpoints.mobile) return 20;
    if (w < Breakpoints.tablet) return 40;
    return 48;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= Breakpoints.tablet) return desktop;
        if (constraints.maxWidth >= Breakpoints.mobile) {
          return tablet ?? desktop;
        }
        return mobile;
      },
    );
  }
}

/// Full-bleed section band with centred, width-capped content.
class SectionContainer extends StatelessWidget {
  final Widget child;
  final Color? color;

  const SectionContainer({super.key, required this.child, this.color});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    return Container(
      width: double.infinity,
      color: color,
      padding: EdgeInsets.symmetric(vertical: isMobile ? 88 : 128),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.contentMax),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveLayout.gutter(context),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
