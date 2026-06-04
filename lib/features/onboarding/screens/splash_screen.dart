import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/services/local_storage_service.dart';
import '../../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final LocalStorageService _storage = LocalStorageService.instance;
  Timer? _autoForwardTimer;

  String _nextRoute() {
    final UserRole? role = _storage.getRole();
    if (role == UserRole.employer) {
      return AppRoutes.employerShell;
    }
    if (role == UserRole.jobSeeker) {
      return _storage.getProfile() == null
          ? AppRoutes.profileSetup
          : AppRoutes.jobSeekerShell;
    }
    return AppRoutes.roleSelection;
  }

  bool get _hasExistingUser => _storage.getRole() != null;

  @override
  void initState() {
    super.initState();
    if (_hasExistingUser) {
      _autoForwardTimer = Timer(const Duration(milliseconds: 1300), () {
        if (mounted) {
          Get.offNamed(_nextRoute());
        }
      });
    }
  }

  @override
  void dispose() {
    _autoForwardTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final bool compactHeight = size.height < 760;
    final bool compactWidth = size.width < 360;
    final bool compact = compactHeight || compactWidth;
    final double logoBoxSize = (size.width * 0.2).clamp(72, 96);
    final double titleSize = (size.width * 0.12).clamp(34, 48);
    final double textSize = compact ? 17 : 21;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFF),
      body: Stack(
        children: <Widget>[
          const Positioned(
            left: -70,
            top: -40,
            child: _SoftBlob(width: 210, height: 180),
          ),
          const Positioned(
            right: -46,
            bottom: -20,
            child: _SoftBlob(width: 170, height: 150),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
                      child: Column(
                        children: <Widget>[
                          Container(
                            width: logoBoxSize,
                            height: logoBoxSize,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: <Color>[Color(0xFF20B0FF), Color(0xFF1944FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x332469FF),
                                  blurRadius: 22,
                                  offset: Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.work_rounded,
                              color: Colors.white,
                              size: logoBoxSize * 0.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: titleSize,
                                  letterSpacing: -0.8,
                                ),
                                children: const <InlineSpan>[
                                  TextSpan(
                                    text: 'AR ',
                                    style: TextStyle(color: Color(0xFF165DFF)),
                                  ),
                                  TextSpan(
                                    text: 'Jobs',
                                    style: TextStyle(color: Color(0xFF0A1B66)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: compact ? 14 : 22),
                          _HeroPhoneMockup(compact: compact, viewportWidth: size.width),
                          SizedBox(height: compact ? 14 : 22),
                          _taglineLine(
                            before: 'Find ',
                            colored: 'Jobs.',
                            size: textSize,
                          ),
                          _taglineLine(
                            before: 'Connect with ',
                            colored: 'Employers.',
                            size: textSize,
                          ),
                          _taglineLine(
                            before: 'Grow Your ',
                            colored: 'Career.',
                            size: textSize,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List<Widget>.generate(4, (int dotIndex) {
                              return Container(
                                width: 11,
                                height: 11,
                                margin: const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  color: dotIndex == 0
                                      ? AppColors.primary
                                      : const Color(0xFFD5DCF0),
                                  shape: BoxShape.circle,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Get.offNamed(_nextRoute());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                  vertical: compact ? 13 : 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    'Get Started',
                                    style: TextStyle(
                                      fontSize: compact ? 18 : 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(width: compact ? 10 : 14),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: compact ? 24 : 28,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _taglineLine({
    required String before,
    required String colored,
    required double size,
  }) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyle(
          color: const Color(0xFF0D1C64),
          fontWeight: FontWeight.w800,
          fontSize: size,
          height: 1.35,
        ),
        children: <InlineSpan>[
          TextSpan(text: before),
          TextSpan(
            text: colored,
            style: const TextStyle(color: Color(0xFF2A66FF)),
          ),
        ],
      ),
    );
  }
}

class _SoftBlob extends StatelessWidget {
  const _SoftBlob({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFFE2EDFF), Color(0xFFF4F8FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}

class _HeroPhoneMockup extends StatelessWidget {
  const _HeroPhoneMockup({required this.compact, required this.viewportWidth});

  final bool compact;
  final double viewportWidth;

  @override
  Widget build(BuildContext context) {
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final bool ultraCompact = compact || textScale > 1.05 || viewportWidth < 355;
    final double phoneWidth = (viewportWidth * 0.56).clamp(176, 220);
    final double iconBubbleSize = ultraCompact ? 38 : 54;
    final double personSize = ultraCompact ? 68 : 102;
    final double panelHeight = ultraCompact ? 216 : 296;

    return SizedBox(
      height: panelHeight,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            left: 8,
            top: compact ? 76 : 92,
            child: Container(
              width: iconBubbleSize,
              height: iconBubbleSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF4AA3FF), Color(0xFF1349FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(
                Icons.search_rounded,
                color: Colors.white,
                size: ultraCompact ? 20 : 30,
              ),
            ),
          ),
          Positioned(
            right: 8,
            top: compact ? 78 : 96,
            child: Container(
              width: iconBubbleSize,
              height: iconBubbleSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF83C1FF), Color(0xFF2B68FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(
                Icons.campaign_rounded,
                color: Colors.white,
                size: ultraCompact ? 20 : 28,
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 0,
            child: _CharacterCard(
              size: personSize,
              icon: Icons.laptop_mac_rounded,
              color: const Color(0xFF2D66FF),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 0,
            child: _CharacterCard(
              size: personSize,
              icon: Icons.person_rounded,
              color: const Color(0xFF3A52C5),
            ),
          ),
          Container(
            width: phoneWidth,
            clipBehavior: Clip.hardEdge,
            padding: EdgeInsets.fromLTRB(
              ultraCompact ? 8 : 14,
              ultraCompact ? 8 : 14,
              ultraCompact ? 8 : 14,
              ultraCompact ? 6 : 12,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(ultraCompact ? 20 : 28),
              border: Border.all(
                color: const Color(0xFF2147A4),
                width: ultraCompact ? 2.5 : 4,
              ),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 16,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(height: ultraCompact ? 1 : 8),
                        Text(
                          'Find Your Dream Job',
                          style: TextStyle(
                            color: const Color(0xFF0F205A),
                            fontWeight: FontWeight.w700,
                            fontSize: ultraCompact ? 10 : 16,
                          ),
                        ),
                        SizedBox(height: ultraCompact ? 4 : 10),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ultraCompact ? 8 : 12,
                            vertical: ultraCompact ? 7 : 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFDCE4FA)),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  'Search jobs...',
                                  style: TextStyle(
                                    color: const Color(0xFFA0AAC9),
                                    fontSize: ultraCompact ? 9 : 12,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.search,
                                color: const Color(0xFF8D9CCA),
                                size: ultraCompact ? 12 : 16,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: ultraCompact ? 4 : 10),
                        _jobRow(
                          color: const Color(0xFF2A7CFF),
                          title: 'UI/UX Designer',
                          subtitle: 'Full-time - Remote',
                          compact: ultraCompact,
                        ),
                        SizedBox(height: ultraCompact ? 3 : 8),
                        _jobRow(
                          color: const Color(0xFF4DB2FF),
                          title: 'Flutter Developer',
                          subtitle: 'Full-time - Bangalore',
                          compact: ultraCompact,
                        ),
                        SizedBox(height: ultraCompact ? 3 : 8),
                        _jobRow(
                          color: const Color(0xFF7E6AFF),
                          title: 'Product Manager',
                          subtitle: 'Full-time - Mumbai',
                          compact: ultraCompact,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _jobRow({
    required Color color,
    required String title,
    required String subtitle,
    required bool compact,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E9FB)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: compact ? 26 : 30,
            height: compact ? 26 : 30,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF11235E),
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 12 : 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF5F6D96),
                    fontSize: compact ? 10 : 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.size,
    required this.icon,
    required this.color,
  });

  final double size;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double radius = size * 0.14;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, color: color, size: math.max(24, size * 0.43)),
    );
  }
}

