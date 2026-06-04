import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/application_model.dart';
import '../../../features/subscription/controllers/subscription_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/info_card.dart';
import '../controllers/job_seeker_controller.dart';

class ProfileSettingsScreen extends StatelessWidget {
  ProfileSettingsScreen({super.key});

  final JobSeekerController controller = Get.find<JobSeekerController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: <Widget>[
        Obx(
          () => Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFCFE8FF), Color(0xFFE7CFFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x1518244A),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 31,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primary,
                        backgroundImage: controller.profileImagePath.value.isEmpty
                            ? null
                            : _profileImageProvider(
                                controller.profileImagePath.value,
                              ),
                        child: controller.profileImagePath.value.isEmpty
                            ? Text(
                                controller.profileDisplayName.value.trim().isEmpty ? 'A' : controller.profileDisplayName.value.trim().substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            controller.profileDisplayName.value.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _planToneColor(
                                subscriptionController.hasPlan,
                              ).withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.workspace_premium_rounded,
                                  size: 15,
                                  color: _planToneColor(
                                    subscriptionController.hasPlan,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  subscriptionController.planLabel,
                                  style: TextStyle(
                                    color: _planToneColor(
                                      subscriptionController.hasPlan,
                                    ),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.language_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Language: ',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12.5,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  controller.preferredLanguage.value,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.toNamed(AppRoutes.editProfile),
                      icon: const Icon(Icons.edit_outlined),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryDark,
                        minimumSize: const Size(46, 46),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E2C72),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Upgrade to unlock premium features',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: () => Get.toNamed(AppRoutes.subscription),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'View Plans',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _ProfileMenuTile(
          title: 'Edit Profile',
          subtitle: 'Update your personal information',
          icon: Icons.person_rounded,
          color: const Color(0xFF4C7CFF),
          onTap: () => Get.toNamed(AppRoutes.editProfile),
        ),
        _ProfileMenuTile(
          title: 'Resume Manager',
          subtitle: 'Create, manage and update resumes',
          icon: Icons.description_rounded,
          color: const Color(0xFF1FB45C),
          onTap: () => _showResumeManagerSheet(context),
        ),
        _ProfileMenuTile(
          title: 'Saved Jobs',
          subtitle: 'View jobs you\'ve saved',
          icon: Icons.bookmark_rounded,
          color: const Color(0xFFF4A100),
          onTap: () => _showSavedJobsSheet(context),
        ),
        _ProfileMenuTile(
          title: 'Application History',
          subtitle: 'Track your job applications',
          icon: Icons.info_rounded,
          color: const Color(0xFF8A4FFF),
          onTap: () => _showApplicationHistorySheet(context),
        ),
        _ProfileMenuTile(
          title: 'Language',
          subtitle: 'Change app language',
          icon: Icons.language_rounded,
          color: const Color(0xFF4C6FFF),
          onTap: () => _showLanguageSheet(context),
        ),
        _ProfileMenuTile(
          title: 'Help & Support',
          subtitle: 'Get help and contact support',
          icon: Icons.support_agent_rounded,
          color: const Color(0xFFFF3F97),
          onTap: () => _showHelpSupportSheet(context),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Get.offAllNamed(AppRoutes.roleSelection),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFFF425D),
            side: const BorderSide(color: Color(0xFFFFC8CF)),
            minimumSize: const Size.fromHeight(58),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          icon: const Icon(Icons.logout_rounded),
          label: const Text(
            'Logout',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Color _planToneColor(bool hasPlan) {
    return hasPlan ? const Color(0xFF2E8A52) : const Color(0xFFFF9C00);
  }

  ImageProvider<Object> _profileImageProvider(String path) {
    if (path.startsWith('http')) {
      return NetworkImage(path);
    }
    return FileImage(File(path));
  }

  Future<void> _showResumeManagerSheet(BuildContext context) async {
    await Get.bottomSheet<void>(
      Container(
        padding: const EdgeInsets.all(AppConstants.padding),
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Resume Manager',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
                const SizedBox(height: 12),
                InfoCard(
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.picture_as_pdf_rounded),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          controller.resumePath.value.isEmpty
                              ? 'No resume uploaded yet'
                              : controller.resumePath.value.split('\\').last,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    runSpacing: 8,
                    children: <Widget>[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await controller.pickResume();
                            await controller.saveProfile();
                          },
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(
                            controller.resumePath.value.isEmpty
                                ? 'Upload Resume'
                                : 'Replace Resume',
                          ),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: controller.resumePath.value.isEmpty
                              ? null
                              : () => controller.openResumeDocument(
                                  controller.resumePath.value,
                                ),
                          icon: const Icon(Icons.visibility_outlined),
                          label: const Text('View Resume'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: Get.back,
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _showSavedJobsSheet(BuildContext context) async {
    final List<String> sampleSavedJobs = <String>[
      'Flutter Developer - TechNova Solutions',
      'Android Developer - OctaSoft Technologies',
      'Web Developer - Brainybeam IT',
    ];

    await Get.bottomSheet<void>(
      Container(
        padding: const EdgeInsets.all(AppConstants.padding),
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Saved Jobs',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
              const SizedBox(height: 12),
              ...sampleSavedJobs.map(
                (String item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InfoCard(
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.bookmark_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: Get.back,
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _showApplicationHistorySheet(BuildContext context) async {
    await Get.bottomSheet<void>(
      Container(
        padding: const EdgeInsets.all(AppConstants.padding),
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Application History',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
                const SizedBox(height: 12),
                ...controller.applications
                    .take(5)
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InfoCard(
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.work_outline_rounded, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      item.jobTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${item.company}  |  ${item.status.label}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: Get.back,
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _showLanguageSheet(BuildContext context) async {
    const List<String> options = <String>[
      'English',
      'Tamil',
      'Hindi',
      'Malayalam',
    ];

    await Get.bottomSheet<void>(
      Container(
        padding: const EdgeInsets.all(AppConstants.padding),
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Language',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
                const SizedBox(height: 8),
                ...options.map((String language) {
                  final bool selected =
                      controller.preferredLanguage.value == language;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => controller.preferredLanguage.value = language,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 4,
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Text(language),
                        ],
                      ),
                    ),
                  );
                }),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: Get.back,
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _showHelpSupportSheet(BuildContext context) async {
    await Get.bottomSheet<void>(
      Container(
        padding: const EdgeInsets.all(AppConstants.padding),
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Help & Support',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
              const SizedBox(height: 12),
              const InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'For any help related to profile, jobs or applications, reach us at:',
                    ),
                    SizedBox(height: 8),
                    Text(
                      'developers.arsolutions@gmail.com',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.back<void>();
                    Get.snackbar(
                      'Support',
                      'Mail us at developers.arsolutions@gmail.com',
                    );
                  },
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: InfoCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

