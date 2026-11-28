import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';

/// Primary (gradient) or secondary (outlined glass) button with hover lift,
/// glow, press-scale and a trailing icon that nudges forward on hover.
class AppButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final IconData? leadingIcon;
  final VoidCallback? onTap;
  final bool filled;
  final bool compact;
  final bool expand;
  final bool loading;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.leadingIcon,
    this.onTap,
    this.filled = true,
    this.compact = false,
    this.expand = false,
    this.loading = false,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _hovered = false;
  bool _pressed = false;

  Widget _icon(IconData icon, Color color, double size) {
    // FontAwesome glyphs need FaIcon to size correctly.
    return icon.fontFamily?.startsWith('FontAwesome') ?? false
        ? FaIcon(icon, size: size - 2, color: color)
        : Icon(icon, size: size, color: color);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null && !widget.loading;
    final hover = _hovered && enabled;
    final fg = widget.filled ? Colors.white : AppColors.textPrimary;
    final iconSize = widget.compact ? 16.0 : 18.0;

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTap: enabled ? widget.onTap : null,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, hover ? -2 : 0, 0),
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 16 : 26,
              vertical: widget.compact ? 10 : 16,
            ),
            decoration: BoxDecoration(
              gradient: widget.filled
                  ? (hover
                        ? AppColors.buttonGradientHover
                        : AppColors.buttonGradient)
                  : null,
              color: widget.filled
                  ? null
                  : Colors.white.withValues(alpha: hover ? 0.08 : 0.03),
              borderRadius: BorderRadius.circular(12),
              border: widget.filled
                  ? null
                  : Border.all(
                      color: hover
                          ? AppColors.accentLight.withValues(alpha: 0.5)
                          : AppColors.cardBorderStrong,
                    ),
              boxShadow: widget.filled && enabled
                  ? [
                      BoxShadow(
                        color: AppColors.accent.withValues(
                          alpha: hover ? 0.45 : 0.22,
                        ),
                        blurRadius: hover ? 32 : 18,
                        spreadRadius: -4,
                        offset: Offset(0, hover ? 12 : 6),
                      ),
                    ]
                  : const [],
            ),
            child: Opacity(
              opacity: enabled || widget.loading ? 1 : 0.5,
              child: Row(
                mainAxisSize: widget.expand
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.loading)
                    SizedBox(
                      width: iconSize,
                      height: iconSize,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    )
                  else ...[
                    if (widget.leadingIcon != null) ...[
                      _icon(widget.leadingIcon!, fg, iconSize),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      widget.label,
                      style: AppTextStyles.buttonText.copyWith(
                        color: fg,
                        fontSize: widget.compact ? 13.5 : 15,
                      ),
                    ),
                    if (widget.icon != null) ...[
                      const SizedBox(width: 10),
                      AnimatedSlide(
                        offset: hover ? const Offset(0.25, 0) : Offset.zero,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        child: _icon(widget.icon!, fg, iconSize),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
