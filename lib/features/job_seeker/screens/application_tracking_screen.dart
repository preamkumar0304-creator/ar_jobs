import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/application_model.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/info_card.dart';
import '../controllers/job_seeker_controller.dart';

class ApplicationTrackingScreen extends StatelessWidget {
  ApplicationTrackingScreen({super.key});

  final JobSeekerController controller = Get.find<JobSeekerController>();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: <Widget>[
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppConstants.padding),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Application Tracking',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.padding,
              0,
              AppConstants.padding,
              10,
            ),
            child: Obx(
              () => Row(
                children: <Widget>[
                  Expanded(
                    child: _statusSummary(
                      'Applied',
                      controller.statusCount(ApplicationStatus.applied),
                      AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statusSummary(
                      'Shortlisted',
                      controller.statusCount(ApplicationStatus.shortlisted),
                      AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statusSummary(
                      'Interview',
                      controller.statusCount(ApplicationStatus.interview),
                      AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statusSummary(
                      'Rejected',
                      controller.statusCount(ApplicationStatus.rejected),
                      AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppConstants.padding),
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: <Widget>[
                Tab(text: 'Applied'),
                Tab(text: 'Shortlisted'),
                Tab(text: 'Interview'),
                Tab(text: 'Rejected'),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: TabBarView(
              children: <Widget>[
                _statusList(ApplicationStatus.applied),
                _statusList(ApplicationStatus.shortlisted),
                _statusList(ApplicationStatus.interview),
                _statusList(ApplicationStatus.rejected),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusList(ApplicationStatus status) {
    return Obx(() {
      final List<ApplicationModel> items = controller.applications
          .where((ApplicationModel element) => element.status == status)
          .toList();
      if (items.isEmpty) {
        return const Center(child: Text('No applications'));
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 112),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, int index) {
          final ApplicationModel item = items[index];
          final Color statusColor = _statusColor(item.status);
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Get.toNamed(
              AppRoutes.jobDetail,
              arguments: controller.resolveJobForApplication(item),
            ),
            child: InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _statusIcon(item.status),
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.jobTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          item.status.label,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.company,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Applied on ${DateFormat('dd MMM yyyy').format(item.appliedAt)}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _statusSummary(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.applied:
        return AppColors.primary;
      case ApplicationStatus.shortlisted:
        return AppColors.success;
      case ApplicationStatus.interview:
        return AppColors.warning;
      case ApplicationStatus.rejected:
        return AppColors.error;
    }
  }

  IconData _statusIcon(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.applied:
        return Icons.assignment_turned_in_outlined;
      case ApplicationStatus.shortlisted:
        return Icons.workspace_premium_outlined;
      case ApplicationStatus.interview:
        return Icons.record_voice_over_outlined;
      case ApplicationStatus.rejected:
        return Icons.block_outlined;
    }
  }
}
