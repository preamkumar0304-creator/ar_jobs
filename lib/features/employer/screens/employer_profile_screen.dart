import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/company_controller.dart';

class EmployerProfileScreen extends StatelessWidget {
  EmployerProfileScreen({super.key});

  final CompanyController companyController = Get.find<CompanyController>();
  final SubscriptionController subscriptionController = Get.find<SubscriptionController>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Profile', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: Color(0xFF0A163A), height: 1.05)),
                    SizedBox(height: 2),
                    Text('Manage your employer account and settings.', style: TextStyle(color: Color(0xFF5E6682)),
                    ),
                  ],
                ),
              ),
              Stack(
                children: <Widget>[
                  _iconBtn(Icons.notifications_none_rounded, () => Get.snackbar('Notifications', 'No new notifications')),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: const Color(0xFFFF4D67), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Obx(() => _accountCard()),
          const SizedBox(height: 10),
          _menuCard(
            icon: Icons.assignment_outlined,
            title: 'Company Profile Setup',
            subtitle: 'Complete your company profile to attract top talent.',
            accent: const Color(0xFF2F6BFF),
            onTap: () => Get.toNamed(AppRoutes.companySetup),
          ),
          _menuCard(
            icon: Icons.receipt_long_outlined,
            title: 'Billing & Subscription',
            subtitle: 'Manage your plans, billing and payment details.',
            accent: const Color(0xFF6A5AF9),
            onTap: () => Get.toNamed(AppRoutes.employerSubscription),
          ),
          _menuCard(
            icon: Icons.public_outlined,
            title: 'Public Company Profile',
            subtitle: 'View and manage how your company appears to job seekers.',
            accent: const Color(0xFF14A38B),
            onTap: () => Get.toNamed(AppRoutes.companyPublicProfile),
          ),
          const SizedBox(height: 8),
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7F8),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF3C9D0)),
            ),
            child: ListTile(
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(color: const Color(0xFFFFEDEF), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.logout_rounded, color: Color(0xFFD9465A)),
              ),
              title: const Text('Logout', style: TextStyle(color: Color(0xFFD9465A), fontWeight: FontWeight.w700)),
              subtitle: const Text('Sign out from your account'),
              trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFFD9465A)),
              onTap: () => Get.offAllNamed(AppRoutes.roleSelection),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7FF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD5DEF8)),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.shield_moon_outlined, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Need help or have questions?', style: TextStyle(color: Color(0xFF131D40), fontWeight: FontWeight.w700)),
                      SizedBox(height: 2),
                      Text('Our support team is always here to help.', style: TextStyle(color: Color(0xFF677092))),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Get.snackbar('Support', 'Contact support action can be connected here'),
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary),
                  child: const Text('Contact Support'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountCard() {
    final String companyName = companyController.companyNameController.text.trim().isEmpty
        ? 'A R SOLUTIONS'
        : companyController.companyNameController.text.trim().toUpperCase();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD6E0FF)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFD6E0FF))),
            child: const Icon(Icons.apartment_rounded, color: AppColors.primary, size: 42),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(companyName, style: const TextStyle(color: Color(0xFF0A163A), fontWeight: FontWeight.w800, fontSize: 18)),
                const SizedBox(height: 2),
                Row(
                  children: <Widget>[
                    const Icon(Icons.verified_rounded, color: AppColors.primary, size: 16),
                    const SizedBox(width: 4),
                    const Text('Employer Account', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subscriptionController.employerPlanLabel, style: const TextStyle(color: Color(0xFF5E6682))),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.companyPublicProfile),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6E9F2)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        leading: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: accent),
        ),
        title: Text(title, style: const TextStyle(color: Color(0xFF0A163A), fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: const TextStyle(color: Color(0xFF677092))),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: accent),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE6E9F2))),
          child: Icon(icon, color: const Color(0xFF303C67)),
        ),
      ),
    );
  }
}
