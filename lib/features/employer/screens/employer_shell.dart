import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/company_controller.dart';
import 'applicants_list_screen.dart';
import 'dashboard.dart';
import 'employer_profile_screen.dart';
import 'post_job_screen.dart';

class EmployerShell extends StatefulWidget {
  const EmployerShell({super.key});

  @override
  State<EmployerShell> createState() => _EmployerShellState();
}

class _EmployerShellState extends State<EmployerShell> {
  final CompanyController companyController = Get.find<CompanyController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  int index = 0;

  late final List<Widget> pages = <Widget>[
    EmployerDashboardScreen(),
    const PostJobScreen(embedded: true),
    ApplicantsListScreen(embedded: true),
    EmployerProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!companyController.hasProfile) {
        Get.offAllNamed(AppRoutes.companySetup);
      }
    });
  }

  Future<void> _onDestinationSelected(int value) async {
    if (value == 1 && !subscriptionController.hasEmployerPlan) {
      final dynamic shouldOpenPostJob = await Get.toNamed(
        AppRoutes.employerSubscription,
        arguments: <String, dynamic>{'redirectToPostJob': true},
      );
      if (shouldOpenPostJob == true || subscriptionController.hasEmployerPlan) {
        setState(() => index = 1);
      }
      return;
    }
    setState(() => index = value);
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool compact = width < 380;
    final double navIconSize = compact ? 20 : 22;
    final double navFontSize = compact ? 10 : 11;
    final double navVerticalPadding = compact ? 6 : 7;
    final double navHorizontalPadding = compact ? 3 : 4;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5FB),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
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
                icon: Icons.grid_view_rounded,
                label: 'Dashboard',
                active: index == 0,
                iconSize: navIconSize,
                fontSize: navFontSize,
                verticalPadding: navVerticalPadding,
                horizontalPadding: navHorizontalPadding,
                onTap: () => _onDestinationSelected(0),
              ),
              _navItem(
                icon: Icons.add_business_rounded,
                label: 'Post Job',
                active: index == 1,
                iconSize: navIconSize,
                fontSize: navFontSize,
                verticalPadding: navVerticalPadding,
                horizontalPadding: navHorizontalPadding,
                onTap: () => _onDestinationSelected(1),
              ),
              _navItem(
                icon: Icons.groups_rounded,
                label: 'Applicants',
                active: index == 2,
                iconSize: navIconSize,
                fontSize: navFontSize,
                verticalPadding: navVerticalPadding,
                horizontalPadding: navHorizontalPadding,
                onTap: () => _onDestinationSelected(2),
              ),
              _navItem(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                active: index == 3,
                iconSize: navIconSize,
                fontSize: navFontSize,
                verticalPadding: navVerticalPadding,
                horizontalPadding: navHorizontalPadding,
                onTap: () => _onDestinationSelected(3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required bool active,
    required double iconSize,
    required double fontSize,
    required double verticalPadding,
    required double horizontalPadding,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: verticalPadding,
            horizontal: horizontalPadding,
          ),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEDEFFF) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: iconSize,
                color: active ? AppColors.primary : const Color(0xFF5E6682),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppColors.primary : const Color(0xFF5E6682),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
