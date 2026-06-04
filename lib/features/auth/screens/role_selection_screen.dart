import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../controllers/role_selection_controller.dart';
import '../widgets/animated_primary_button.dart';
import '../widgets/role_selection_card.dart';

class RoleSelectionScreen extends StatelessWidget {
  RoleSelectionScreen({super.key});

  final RoleSelectionController controller = Get.find<RoleSelectionController>();

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final EdgeInsets devicePadding = MediaQuery.paddingOf(context);
    final double availableHeight =
        size.height - devicePadding.top - devicePadding.bottom;
    final bool compact = size.width < 390;
    final double widthScale = size.width / 390;
    final double heightScale = availableHeight / 844;
    final double uiScale = math.min(widthScale, heightScale).clamp(0.74, 1.0);
    final double horizontalPadding = compact ? 18 : 24;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFF7F9FF), Color(0xFFFDFEFF)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              Positioned(
                top: 42 * uiScale,
                left: 18 * uiScale,
                child: _floatingDot(const Color(0xFFCEE0FF), 5.8 * uiScale),
              ),
              Positioned(
                top: 66 * uiScale,
                right: 18 * uiScale,
                child: _dotGrid(uiScale),
              ),
              Positioned(
                bottom: 170 * uiScale,
                right: 34 * uiScale,
                child: _floatingDot(const Color(0xFFCFE1FF), 4.2 * uiScale),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                        final double titleSize = 39 * uiScale;

                        return Column(
                          children: <Widget>[
                            SizedBox(height: 4 * uiScale),
                            _logoBadge(uiScale),
                            SizedBox(height: 10 * uiScale),
                            Text(
                              'Select Your Role',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.manrope(
                                fontSize: titleSize,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0A1535),
                              ),
                            ),
                            SizedBox(height: 4 * uiScale),
                            Text(
                              'Choose how you want to continue',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.manrope(
                                fontSize: 18 * uiScale,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF6D7A92),
                              ),
                            ),
                            Container(
                              margin: EdgeInsets.only(
                                top: 10 * uiScale,
                                bottom: 12 * uiScale,
                              ),
                              width: 44 * uiScale,
                              height: 3 * uiScale,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50),
                                color: AppColors.primary,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: <Widget>[
                                  Obx(
                                    () => RoleSelectionCard(
                                      title: 'Job Seeker',
                                      subtitle: 'Find jobs and apply faster',
                                      icon: Icons.person_outline_rounded,
                                      selected:
                                          controller.selectedRole.value ==
                                          UserRole.jobSeeker,
                                      onTap: () =>
                                          controller.selectRole(UserRole.jobSeeker),
                                      gradient: const <Color>[
                                        Color(0xFFFDFEFF),
                                        Color(0xFFF8FBFF),
                                      ],
                                      glowColor: const Color(0xFF2D66FF),
                                      iconBackground: const Color(0xFFEAF0FF),
                                      iconColor: const Color(0xFF2D66FF),
                                      scale: uiScale * 0.96,
                                      chips: const <FeatureChipConfig>[
                                        FeatureChipConfig(
                                          label: 'Find Jobs',
                                          icon: Icons.search_rounded,
                                          foregroundColor: Color(0xFF2D66FF),
                                          backgroundColor: Color(0xFFEDF3FF),
                                        ),
                                        FeatureChipConfig(
                                          label: 'Apply Easily',
                                          icon: Icons.send_rounded,
                                          foregroundColor: Color(0xFF2D66FF),
                                          backgroundColor: Color(0xFFEDF3FF),
                                        ),
                                        FeatureChipConfig(
                                          label: 'Track Progress',
                                          icon: Icons.insert_chart_outlined_rounded,
                                          foregroundColor: Color(0xFF2D66FF),
                                          backgroundColor: Color(0xFFEDF3FF),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 10 * uiScale),
                                  Obx(
                                    () => RoleSelectionCard(
                                      title: 'Employer',
                                      subtitle: 'Post jobs and manage applicants',
                                      icon: Icons.apartment_rounded,
                                      selected:
                                          controller.selectedRole.value ==
                                          UserRole.employer,
                                      onTap: () =>
                                          controller.selectRole(UserRole.employer),
                                      gradient: const <Color>[
                                        Color(0xFFFEFFFE),
                                        Color(0xFFF8FFFB),
                                      ],
                                      glowColor: const Color(0xFF22A67A),
                                      iconBackground: const Color(0xFFE9F8F2),
                                      iconColor: const Color(0xFF22A67A),
                                      scale: uiScale * 0.96,
                                      chips: const <FeatureChipConfig>[
                                        FeatureChipConfig(
                                          label: 'Post Jobs',
                                          icon: Icons.post_add_rounded,
                                          foregroundColor: Color(0xFF20916B),
                                          backgroundColor: Color(0xFFEAF9F3),
                                        ),
                                        FeatureChipConfig(
                                          label: 'Manage Applicants',
                                          icon: Icons.groups_rounded,
                                          foregroundColor: Color(0xFF20916B),
                                          backgroundColor: Color(0xFFEAF9F3),
                                        ),
                                        FeatureChipConfig(
                                          label: 'Hire Top Talent',
                                          icon: Icons.star_border_rounded,
                                          foregroundColor: Color(0xFF20916B),
                                          backgroundColor: Color(0xFFEAF9F3),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 10 * uiScale),
                                  Expanded(
                                    child: _bottomIllustration(scale: uiScale),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 8 * uiScale),
                            AnimatedPrimaryButton(
                              label: 'Continue',
                              onPressed: controller.onContinue,
                              scale: uiScale,
                              gradient: const <Color>[
                                Color(0xFF3C72FF),
                                Color(0xFF2655F5),
                              ],
                            ),
                            SizedBox(height: 8 * uiScale),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logoBadge(double scale) {
    return Container(
      width: 112 * scale,
      height: 112 * scale,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.8),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF2F6BFF).withValues(alpha: 0.20),
            blurRadius: 44,
            spreadRadius: 2,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 72 * scale,
          height: 72 * scale,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22 * scale),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFF4F82FF), Color(0xFF2450E7)],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF2D66FF).withValues(alpha: 0.4),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(
            Icons.work_rounded,
            color: Colors.white,
            size: 38 * scale,
          ),
        ),
      ),
    );
  }

  Widget _bottomIllustration({required double scale}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24 * scale),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF0F5FF), Color(0xFFE9F0FF)],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: 18,
            top: 18,
            child: Icon(
              Icons.add_rounded,
              color: const Color(0xFF91AEF6).withValues(alpha: 0.85),
            ),
          ),
          Positioned(
            right: 18,
            top: 36,
            child: Icon(
              Icons.add_rounded,
              color: const Color(0xFF91AEF6).withValues(alpha: 0.8),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 8,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                _personIllustration(
                  color: const Color(0xFF2F6BFF),
                  laptopColor: const Color(0xFFBFD2FF),
                  scale: scale,
                ),
                _floatingPanel(scale),
                _personIllustration(
                  color: const Color(0xFF22A67A),
                  laptopColor: const Color(0xFFBEDFD4),
                  scale: scale,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _personIllustration({
    required Color color,
    required Color laptopColor,
    required double scale,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        CircleAvatar(
          radius: 15 * scale,
          backgroundColor: Colors.white,
          child: Icon(Icons.person_rounded, color: color, size: 17 * scale),
        ),
        SizedBox(height: 6 * scale),
        Container(
          width: 46 * scale,
          height: 35 * scale,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        Transform.translate(
          offset: Offset(0, -6 * scale),
          child: Container(
            width: 54 * scale,
            height: 13 * scale,
            decoration: BoxDecoration(
              color: laptopColor,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _floatingPanel(double scale) {
    return Container(
      width: 92 * scale,
      height: 62 * scale,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF6C84BF).withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.badge_rounded,
            color: const Color(0xFF2D66FF),
            size: 18 * scale,
          ),
          SizedBox(height: 1 * scale),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.star_rounded,
                size: 11 * scale,
                color: const Color(0xFFF8B84E),
              ),
              Icon(
                Icons.star_rounded,
                size: 11 * scale,
                color: const Color(0xFFF8B84E),
              ),
              Icon(
                Icons.star_rounded,
                size: 11 * scale,
                color: const Color(0xFFF8B84E),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _floatingDot(Color color, double size) {
    return Container(
      width: size * 4,
      height: size * 4,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.55),
      ),
    );
  }

  Widget _dotGrid(double scale) {
    return Wrap(
      spacing: 6 * scale,
      runSpacing: 6 * scale,
      children: List<Widget>.generate(
        20,
        (int index) => Container(
          width: 5 * scale,
          height: 5 * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFDCE8FF).withValues(alpha: 0.88),
          ),
        ),
      ),
    );
  }
}





