import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/data/portfolio_data.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/app_button.dart';
import '../widgets/hover_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/section_title.dart';
import '../widgets/ui_kit.dart';

// ── EmailJS credentials ──────────────────────────────────────────────────────
// https://www.emailjs.com → Services, Templates, Account → Public Key
const _kEmailJsServiceId = 'service_7pt2jkd';
const _kEmailJsTemplateId = 'template_3nd1t7n';
const _kEmailJsPublicKey = 'OGIMeEOdE9zFgR_iK';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Ambient glow behind the section.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.6, 0.2),
                  radius: 0.9,
                  colors: [
                    AppColors.accent.withValues(alpha: 0.10),
                    AppColors.background.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        SectionContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                label: '07 — Contact',
                title: "Let's Connect",
                subtitle:
                    "I'm currently open to new opportunities. Whether you have "
                    'a project in mind or just want to say hi — my inbox is '
                    'always open!',
              ),
              LayoutBuilder(
                builder: (context, c) => c.maxWidth >= 900
                    ? const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: _ContactInfo()),
                          SizedBox(width: 48),
                          Expanded(flex: 6, child: _ContactForm()),
                        ],
                      )
                    : const Column(
                        children: [
                          _ContactInfo(),
                          SizedBox(height: 40),
                          _ContactForm(),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactInfo extends StatelessWidget {
  const _ContactInfo();

  @override
  Widget build(BuildContext context) {
    return AnimatedFadeSlide(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ContactTile(
            icon: FontAwesomeIcons.envelope,
            label: 'Email',
            value: PortfolioData.email,
            onTap: () => openUrl('mailto:${PortfolioData.email}'),
          ),
          const SizedBox(height: 14),
          _ContactTile(
            icon: FontAwesomeIcons.phone,
            label: 'Phone',
            value: PortfolioData.phone,
            onTap: () =>
                openUrl('tel:${PortfolioData.phone.replaceAll(' ', '')}'),
          ),
          const SizedBox(height: 14),
          const _ContactTile(
            icon: FontAwesomeIcons.locationDot,
            label: 'Location',
            value: PortfolioData.location,
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              AppButton(
                label: 'LinkedIn',
                leadingIcon: FontAwesomeIcons.linkedinIn,
                filled: false,
                compact: true,
                onTap: () => openUrl(PortfolioData.linkedIn),
              ),
              AppButton(
                label: 'GitHub',
                leadingIcon: FontAwesomeIcons.github,
                filled: false,
                compact: true,
                onTap: () => openUrl(PortfolioData.github),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HoverCard(
      padding: const EdgeInsets.all(20),
      radius: 18,
      lift: 3,
      onTap: onTap,
      builder: (context, hovered) => Row(
        children: [
          IconBox(icon: icon, size: 46),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: AppTextStyles.label.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            AnimatedSlide(
              offset: hovered ? const Offset(0.15, -0.15) : Offset.zero,
              duration: const Duration(milliseconds: 250),
              child: Icon(
                Icons.arrow_outward_rounded,
                size: 18,
                color: hovered ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Contact form ──────────────────────────────────────────────────────────────

class _ContactForm extends StatefulWidget {
  const _ContactForm();

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _submitted = false;
  bool _sending = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _sending = true;
      _errorMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': _kEmailJsServiceId,
          'template_id': _kEmailJsTemplateId,
          'user_id': _kEmailJsPublicKey,
          'template_params': {
            'title': 'Portfolio message from ${_nameCtrl.text.trim()}',
            'name': _nameCtrl.text.trim(),
            'message': _messageCtrl.text.trim(),
            'email': _emailCtrl.text.trim(),
          },
        }),
      );
      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          _submitted = true;
          _sending = false;
        });
      } else {
        setState(() {
          _sending = false;
          _errorMessage =
              'Failed to send (${response.statusCode}). Please try again.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _errorMessage =
            'Network error. Please check your connection and try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return AnimatedFadeSlide(
      delay: const Duration(milliseconds: 150),
      child: HoverCard(
        lift: 0,
        radius: 24,
        padding: EdgeInsets.all(isMobile ? 22 : 36),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SizeTransition(sizeFactor: anim, child: child),
          ),
          child: _submitted
              ? const _SuccessMessage()
              : _buildForm(context),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final name = _FormField(
      controller: _nameCtrl,
      label: 'Your name',
      icon: Icons.person_outline_rounded,
      enabled: !_sending,
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Name is required' : null,
    );
    final email = _FormField(
      controller: _emailCtrl,
      label: 'Your email',
      icon: Icons.alternate_email_rounded,
      enabled: !_sending,
      keyboardType: TextInputType.emailAddress,
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Email is required';
        if (!v.contains('@')) return 'Enter a valid email';
        return null;
      },
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Send a message',
            style: AppTextStyles.cardTitle.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            "Fill in the form and I'll get back to you.",
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 480
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: name),
                      const SizedBox(width: 16),
                      Expanded(child: email),
                    ],
                  )
                : Column(children: [name, const SizedBox(height: 16), email]),
          ),
          const SizedBox(height: 16),
          _FormField(
            controller: _messageCtrl,
            label: 'Message',
            maxLines: 6,
            enabled: !_sending,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Message is required' : null,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 16,
                  color: AppColors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 300.ms).shakeX(hz: 4, amount: 3),
          ],
          const SizedBox(height: 24),
          AppButton(
            label: 'Send Message',
            icon: Icons.send_rounded,
            expand: true,
            loading: _sending,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final int maxLines;
  final bool enabled;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _FormField({
    required this.controller,
    required this.label,
    this.icon,
    this.maxLines = 1,
    this.enabled = true,
    this.keyboardType,
    this.validator,
  });

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      enabled: enabled,
      validator: validator,
      keyboardType: keyboardType,
      cursorColor: AppColors.accentLight,
      style: GoogleFonts.inter(fontSize: 15, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        labelStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
        floatingLabelStyle: AppTextStyles.bodySmall.copyWith(
          color: AppColors.accentLight,
        ),
        prefixIcon: icon == null
            ? null
            : Icon(icon, size: 18, color: AppColors.textMuted),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.03),
        hoverColor: Colors.white.withValues(alpha: 0.05),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: _border(AppColors.cardBorder),
        enabledBorder: _border(AppColors.cardBorder),
        disabledBorder: _border(AppColors.divider),
        focusedBorder: _border(AppColors.accent, 1.5),
        errorBorder: _border(AppColors.error.withValues(alpha: 0.7)),
        focusedErrorBorder: _border(AppColors.error, 1.5),
        errorStyle: AppTextStyles.bodySmall.copyWith(
          color: AppColors.error,
          fontSize: 12,
          height: 1.2,
        ),
      ),
    );
  }
}

class _SuccessMessage extends StatelessWidget {
  const _SuccessMessage();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success.withValues(alpha: 0.12),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.success,
                    size: 38,
                  ),
                )
                .animate()
                .scaleXY(
                  begin: 0.4,
                  end: 1,
                  duration: 700.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 300.ms),
            const SizedBox(height: 20),
            Text(
              'Message sent!',
              style: AppTextStyles.cardTitle.copyWith(fontSize: 22),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 8),
            Text(
              "Thanks for reaching out. I'll get back to you soon!",
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),
          ],
        ),
      ),
    );
  }
}
