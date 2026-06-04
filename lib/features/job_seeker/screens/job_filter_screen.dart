import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../widgets/info_card.dart';
import '../controllers/job_seeker_controller.dart';

class JobFilterScreen extends StatelessWidget {
  JobFilterScreen({super.key});

  final JobSeekerController controller = Get.find<JobSeekerController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Filters'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              controller.resetFilters();
              Get.snackbar('Reset', 'All filters reset');
            },
            child: const Text('Reset'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: controller.resetFilters,
                  child: const Text('Clear All'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    controller.applyAdvancedFilters();
                    Get.back<void>();
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          children: <Widget>[
            _section(
              title: 'Search',
              child: Column(
                children: <Widget>[
                  TextFormField(
                    initialValue: controller.searchQuery.value,
                    decoration: const InputDecoration(
                      hintText: 'Search title, company, keyword',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: controller.updateSearch,
                  ),
                  const SizedBox(height: 8),
                  if (controller.recentSearches.isNotEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: controller.recentSearches
                            .map(
                              (String item) => ActionChip(
                                label: Text(item),
                                onPressed: () => controller.updateSearch(item),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),
            _section(
              title: 'Location',
              child: Column(
                children: <Widget>[
                  _dropdown(
                    value: controller.selectedLocationFilter.value,
                    items: controller.locationFilterOptions,
                    onChanged: controller.updateLocationFilter,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Remote jobs only'),
                    value: controller.remoteOnlyFilter.value,
                    onChanged: controller.updateRemoteOnly,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Nearby jobs'),
                    value: controller.nearbyJobsFilter.value,
                    onChanged: controller.updateNearbyOnly,
                  ),
                ],
              ),
            ),
            _section(
              title: 'Experience',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.experienceFilterOptions.map((String item) {
                  final bool selected =
                      controller.selectedExperienceFilter.value == item;
                  return ChoiceChip(
                    label: Text(item),
                    selected: selected,
                    onSelected: (_) => controller.updateExperienceFilter(item),
                  );
                }).toList(),
              ),
            ),
            _section(
              title: 'Salary Range',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  RangeSlider(
                    values: controller.salaryRangeFilter.value,
                    min: 0,
                    max: 200000,
                    divisions: 40,
                    labels: RangeLabels(
                      controller.salaryRangeFilter.value.start.round().toString(),
                      controller.salaryRangeFilter.value.end.round().toString(),
                    ),
                    onChanged: controller.updateSalaryRange,
                  ),
                  Text(
                    'Min: ${controller.salaryRangeFilter.value.start.round()}   Max: ${controller.salaryRangeFilter.value.end.round()}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            _section(
              title: 'Job Type',
              child: _dropdown(
                value: controller.selectedJobTypeFilter.value,
                items: controller.jobTypeFilterOptions,
                onChanged: controller.updateJobTypeFilter,
              ),
            ),
            _section(
              title: 'Work Mode',
              child: _dropdown(
                value: controller.selectedWorkModeFilter.value,
                items: controller.workModeFilterOptions,
                onChanged: controller.updateWorkModeFilter,
              ),
            ),
            _section(
              title: 'Industry',
              child: _dropdown(
                value: controller.selectedIndustryFilter.value,
                items: controller.industryFilterOptions,
                onChanged: controller.updateIndustryFilter,
              ),
            ),
            _section(
              title: 'Company Type',
              child: _dropdown(
                value: controller.selectedCompanyFilter.value,
                items: controller.companyFilterOptions,
                onChanged: controller.updateCompanyFilter,
              ),
            ),
            _section(
              title: 'Skills',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.availableSkills.map((String item) {
                  final bool selected =
                      controller.selectedSkillFilters.contains(item);
                  return FilterChip(
                    label: Text(item),
                    selected: selected,
                    onSelected: (_) => controller.toggleSkillFilter(item),
                  );
                }).toList(),
              ),
            ),
            _section(
              title: 'Date Posted',
              child: _dropdown(
                value: controller.selectedDatePostedFilter.value,
                items: controller.datePostedFilterOptions,
                onChanged: controller.updateDatePostedFilter,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    final String selected = items.contains(value) ? value : items.first;
    return DropdownButtonFormField<String>(
      initialValue: selected,
      items: items
          .map(
            (String item) => DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            ),
          )
          .toList(),
      onChanged: (String? value) {
        if (value != null) {
          onChanged(value);
        }
      },
      decoration: const InputDecoration(),
    );
  }
}
