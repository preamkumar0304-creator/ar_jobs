import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/job_card.dart';
import '../controllers/job_seeker_controller.dart';

class JobListingScreen extends StatelessWidget {
  JobListingScreen({super.key, this.embedded = false});

  final JobSeekerController controller = Get.find<JobSeekerController>();
  final TextEditingController searchController = TextEditingController();
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final Widget content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: <Widget>[
          _header(context),
          const SizedBox(height: 14),
          _searchRow(context),
          const SizedBox(height: 14),
          _quickFilterRow(),
          const SizedBox(height: 12),
          Expanded(child: _jobList()),
        ],
      ),
    );

    if (embedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: content),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: <Widget>[
        if (!embedded)
          IconButton(
            onPressed: () => Get.back<void>(),
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
              side: const BorderSide(color: AppColors.border),
            ),
          ),
        if (!embedded) const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const <Widget>[
              Text(
                'Job Listings',
                style: TextStyle(
                  fontSize: 40 / 2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Find the right job for you',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        Obx(
          () => Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              IconButton(
                onPressed: () => Get.toNamed(AppRoutes.notifications),
                icon: const Icon(Icons.notifications_none_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryDark,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.all(14),
                ),
              ),
              if (controller.notifications.isNotEmpty)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6E86),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${controller.notifications.length}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _searchRow(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: AppTextField(
            controller: searchController,
            hint: 'Search jobs, roles or companies',
            prefixIcon: const Icon(Icons.search_rounded),
            onChanged: controller.updateSearch,
          ),
        ),
        const SizedBox(width: 10),
        Obx(
          () => Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              IconButton(
                onPressed: () => Get.toNamed(AppRoutes.jobFilters),
                icon: const Icon(Icons.filter_alt_outlined),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFEFEDFF),
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(56, 56),
                ),
              ),
              if (controller.activeFilterCount > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${controller.activeFilterCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickFilterRow() {
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            _filterChip(
              label: 'All Jobs',
              icon: Icons.grid_view_rounded,
              selected:
                  controller.selectedJobTypeFilter.value == 'Any' &&
                  !controller.remoteOnlyFilter.value,
              onTap: () {
                controller.updateJobTypeFilter('Any');
                controller.updateRemoteOnly(false);
              },
            ),
            const SizedBox(width: 10),
            _filterChip(
              label: 'Full Time',
              icon: Icons.work_outline_rounded,
              selected: controller.selectedJobTypeFilter.value == 'Full Time',
              onTap: () {
                controller.updateRemoteOnly(false);
                controller.updateJobTypeFilter('Full Time');
              },
            ),
            const SizedBox(width: 10),
            _filterChip(
              label: 'Part Time',
              icon: Icons.timelapse_rounded,
              selected: controller.selectedJobTypeFilter.value == 'Part Time',
              onTap: () {
                controller.updateRemoteOnly(false);
                controller.updateJobTypeFilter('Part Time');
              },
            ),
            const SizedBox(width: 10),
            _filterChip(
              label: 'Remote',
              icon: Icons.wifi_tethering_rounded,
              selected: controller.remoteOnlyFilter.value,
              onTap: () {
                controller.updateJobTypeFilter('Any');
                controller.updateRemoteOnly(!controller.remoteOnlyFilter.value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF0EEFF) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? const Color(0xFFCFC8FF) : AppColors.border,
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              size: 19,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _jobList() {
    return Obx(
      () {
        final jobs = controller.filteredJobs;
        if (jobs.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.search_off_rounded,
                  size: 42,
                  color: AppColors.textLight,
                ),
                const SizedBox(height: 10),
                const Text('No jobs found for selected filters'),
                TextButton(
                  onPressed: controller.resetFilters,
                  child: const Text('Reset filters'),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => controller.initialize(),
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 110),
            itemCount: jobs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, int index) {
              final job = jobs[index];
              return JobCard(
                job: job,
                isBookmarked: controller.bookmarkedJobIds.contains(job.id),
                onBookmarkTap: () => controller.toggleBookmark(job.id),
                onTap: () => Get.toNamed(AppRoutes.jobDetail, arguments: job),
              );
            },
          ),
        );
      },
    );
  }
}
