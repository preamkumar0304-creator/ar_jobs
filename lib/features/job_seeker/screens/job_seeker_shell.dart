import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import 'application_tracking_screen.dart';
import 'home_dashboard_screen.dart';
import 'job_listing_screen.dart';
import 'messages_tab_screen.dart';
import 'profile_settings_screen.dart';

class JobSeekerShell extends StatefulWidget {
  const JobSeekerShell({super.key});

  @override
  State<JobSeekerShell> createState() => _JobSeekerShellState();
}

class _JobSeekerShellState extends State<JobSeekerShell> {
  int index = 0;

  late final List<Widget> pages = <Widget>[
    HomeDashboardScreen(),
    JobListingScreen(embedded: true),
    ApplicationTrackingScreen(),
    const MessagesTabScreen(),
    ProfileSettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    final dynamic args = Get.arguments;
    final int? initialIndex = args is int ? args : null;
    if (initialIndex != null &&
        initialIndex >= 0 &&
        initialIndex < pages.length) {
      index = initialIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool compact = width < 380;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              _navItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
                active: index == 0,
                compact: compact,
                onTap: () => setState(() => index = 0),
              ),
              _navItem(
                icon: Icons.work_outline_rounded,
                activeIcon: Icons.work_rounded,
                label: 'Jobs',
                active: index == 1,
                compact: compact,
                onTap: () => setState(() => index = 1),
              ),
              _navItem(
                icon: Icons.assignment_turned_in_outlined,
                activeIcon: Icons.assignment_turned_in_rounded,
                label: 'Applied',
                active: index == 2,
                compact: compact,
                onTap: () => setState(() => index = 2),
              ),
              _navItem(
                icon: Icons.chat_bubble_outline_rounded,
                activeIcon: Icons.chat_bubble_rounded,
                label: 'Messages',
                active: index == 3,
                compact: compact,
                onTap: () => setState(() => index = 3),
              ),
              _navItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Profile',
                active: index == 4,
                compact: compact,
                onTap: () => setState(() => index = 4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool active,
    required bool compact,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: compact ? 8 : 9,
            horizontal: compact ? 4 : 5,
          ),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFECEBFF) : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                active ? activeIcon : icon,
                size: compact ? 22 : 23,
                color: active ? AppColors.primary : const Color(0xFF67718C),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 11 : 12,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppColors.primary : const Color(0xFF67718C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
