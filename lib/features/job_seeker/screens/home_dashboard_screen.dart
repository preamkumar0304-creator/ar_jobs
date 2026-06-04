import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/info_card.dart';
import '../../../widgets/job_card.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/job_seeker_controller.dart';

class HomeDashboardScreen extends StatelessWidget {
  HomeDashboardScreen({super.key});

  final JobSeekerController controller = Get.find<JobSeekerController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool compact = width < 380;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Good to see you, ${controller.greetingName.value.toUpperCase()}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Job Seeker\nDashboard',
                        style: TextStyle(
                          fontSize: compact ? 52 / 2 : 58 / 2,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                          height: 1.04,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Obx(
                () => _iconBtn(
                  icon: Icons.notifications_none_rounded,
                  badge: controller.notifications.length,
                  onTap: () => Get.toNamed(AppRoutes.notifications),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _planCountdownCard(compact),
          const SizedBox(height: 14),
          Obx(
            () => _profileStrengthCard(
              context: context,
              compact: compact,
              percent: controller.profileStrength.value,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Recommended Jobs',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.jobListing),
                icon: const Icon(Icons.chevron_right_rounded),
                label: const Text(
                  'View all',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Obx(() {
            if (controller.jobs.isEmpty) {
              return const InfoCard(
                child: Text('No job recommendations yet. Please check again.'),
              );
            }
            return Column(
              children: controller.jobs
                  .take(3)
                  .map(
                    (job) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: JobCard(
                        job: job,
                        isBookmarked: controller.bookmarkedJobIds.contains(job.id),
                        onBookmarkTap: () => controller.toggleBookmark(job.id),
                        onTap: () =>
                            Get.toNamed(AppRoutes.jobDetail, arguments: job),
                      ),
                    ),
                  )
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _iconBtn({
    required IconData icon,
    required int badge,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x0A182448),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Center(child: Icon(icon, size: 27, color: AppColors.primaryDark)),
              if (badge > 0)
                Positioned(
                  right: 5,
                  top: 6,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6E86),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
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

  Widget _planCountdownCard(bool compact) {
    return Obx(
      () {
        final bool active = subscriptionController.hasPlan;
        final String title = active ? 'Plan Active' : 'Subscription Required';
        final String subtitle = active
            ? subscriptionController.planExpiryLabel
            : 'Activate a plan to apply for jobs';
        return Container(
          padding: EdgeInsets.all(compact ? 14 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              colors: <Color>[AppColors.gradientStart, AppColors.gradientEnd],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x334E5EFF),
                blurRadius: 22,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: compact ? 56 : 62,
                height: compact ? 56 : 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.24),
                  ),
                ),
                child: const Icon(Icons.workspace_premium_rounded, color: Colors.amber),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 17 : 19,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        subscriptionController.planLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => Get.toNamed(AppRoutes.subscription),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
                child: Text(active ? 'Upgrade' : 'Activate'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _profileStrengthCard({
    required BuildContext context,
    required bool compact,
    required int percent,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0D15224A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: compact ? 68 : 76,
            height: compact ? 68 : 76,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CircularProgressIndicator(
                  value: percent / 100,
                  strokeWidth: 7,
                  color: AppColors.primary,
                  backgroundColor: const Color(0xFFDDE4FF),
                  strokeCap: StrokeCap.round,
                ),
                Text(
                  '$percent%',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: compact ? 15 : 17,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Profile Strength',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Complete your profile to improve\njob recommendations.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.3,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.profileSetup),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.inputBackground,
              foregroundColor: AppColors.primary,
            ),
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
        ],
      ),
    );
  }
}
