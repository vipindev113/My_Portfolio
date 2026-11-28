import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../sections/about_section.dart';
import '../sections/achievements_section.dart';
import '../sections/contact_section.dart';
import '../sections/experience_section.dart';
import '../sections/footer_section.dart';
import '../sections/hero_section.dart';
import '../sections/personal_projects_section.dart';
import '../sections/projects_section.dart';
import '../sections/skills_section.dart';
import '../widgets/nav_bar.dart';
import '../widgets/tech_marquee.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();

  // One key per nav-linked section:
  // 0 About, 1 Skills, 2 Experience, 3 Projects, 4 Personal, 5 Contact.
  final List<GlobalKey> _sectionKeys = List.generate(6, (_) => GlobalKey());

  void _scrollToSection(int index) {
    final ctx = _sectionKeys[index].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
    );
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _section(int index, Widget child) =>
      KeyedSubtree(key: _sectionKeys[index], child: child);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeroSection(
                    onViewWork: () => _scrollToSection(3),
                    onContact: () => _scrollToSection(5),
                    onScrollDown: () => _scrollToSection(0),
                  ),
                  const TechMarquee(),
                  _section(0, const AboutSection()),
                  _section(1, const SkillsSection()),
                  _section(2, const ExperienceSection()),
                  _section(3, const ProjectsSection()),
                  _section(4, const PersonalProjectsSection()),
                  const AchievementsSection(),
                  _section(5, const ContactSection()),
                  FooterSection(onBackToTop: _scrollToTop),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NavBar(
              scrollController: _scrollController,
              sectionKeys: _sectionKeys,
              onLogoTap: _scrollToTop,
            ),
          ),
          Positioned(
            right: 24,
            bottom: 24,
            child: BackToTopButton(
              controller: _scrollController,
              onTap: _scrollToTop,
            ),
          ),
        ],
      ),
    );
  }
}
