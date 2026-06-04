import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/applicant_model.dart';
import '../../../data/models/job_model.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/info_card.dart';
import '../controllers/job_controller.dart';

class EmployerMetricDetailsScreen extends StatelessWidget {
  EmployerMetricDetailsScreen({super.key});

  final JobController controller = Get.find<JobController>();

  static const String totalJobs = 'total_jobs';
  static const String activeJobs = 'active_jobs';
  static const String totalApplicants = 'total_applicants';
  static const String shortlisted = 'shortlisted';

  @override
  Widget build(BuildContext context) {
    final String metric = (Get.arguments as String?) ?? totalJobs;
    final _MetricConfig config = _configFor(metric);

    return Scaffold(
      appBar: AppBar(title: Text(config.title)),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.padding),
        child: Obx(() {
          if (config.type == _MetricType.jobs) {
            final List<JobModel> jobs = config.jobsBuilder(controller);
            if (jobs.isEmpty) {
              return const Center(child: Text('No records available'));
            }
            return ListView.separated(
              itemCount: jobs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, int index) {
                final JobModel job = jobs[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () =>
                      Get.toNamed(AppRoutes.employerJobDetail, arguments: job),
                  child: InfoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                job.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF0FF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                job.status,
                                style: const TextStyle(
                                  color: Color(0xFF2042AA),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('${job.location} - ${job.jobType}'),
                        const SizedBox(height: 6),
                        Text(
                          job.salaryRange,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: job.skills
                              .take(6)
                              .map((String skill) => Chip(label: Text(skill)))
                              .toList(),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            if (job.isActive)
                              OutlinedButton.icon(
                                onPressed: () => controller.pauseJob(job.id),
                                icon: const Icon(
                                  Icons.pause_circle_outline,
                                  size: 16,
                                ),
                                label: const Text('Pause'),
                              ),
                            if (job.isPaused)
                              OutlinedButton.icon(
                                onPressed: () => controller.activateJob(job.id),
                                icon: const Icon(
                                  Icons.play_circle_outline,
                                  size: 16,
                                ),
                                label: const Text('Resume'),
                              ),
                            OutlinedButton.icon(
                              onPressed: () => _confirmDeleteJob(job),
                              icon: const Icon(Icons.delete_outline, size: 16),
                              label: const Text('Delete'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red.shade700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          final List<ApplicantModel> applicants =
              config.applicantsBuilder(controller);
          if (applicants.isEmpty) {
            return const Center(child: Text('No records available'));
          }
          return ListView.separated(
            itemCount: applicants.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, int index) {
              final ApplicantModel applicant = applicants[index];
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () =>
                    Get.toNamed(AppRoutes.applicantDetail, arguments: applicant),
                child: InfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const CircleAvatar(
                            child: Icon(Icons.person_outline),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  applicant.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${applicant.title} - ${applicant.experience}',
                                ),
                              ],
                            ),
                          ),
                          Text(
                            applicant.status,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(applicant.location),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: applicant.skills
                            .take(6)
                            .map((String skill) => Chip(label: Text(skill)))
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          if (metric == shortlisted)
                            OutlinedButton.icon(
                              onPressed: () {
                                controller.removeFromShortlist(applicant);
                                Get.snackbar(
                                  'Updated',
                                  '${applicant.name} removed from shortlisted',
                                );
                              },
                              icon: const Icon(Icons.remove_circle_outline, size: 16),
                              label: const Text('Remove'),
                            ),
                          OutlinedButton.icon(
                            onPressed: () => _confirmDeleteApplicant(applicant),
                            icon: const Icon(Icons.delete_outline, size: 16),
                            label: const Text('Delete'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }

  _MetricConfig _configFor(String key) {
    switch (key) {
      case activeJobs:
        return _MetricConfig.jobs(
          title: 'Active Jobs',
          jobsBuilder: (JobController controller) => controller.openJobs,
        );
      case totalApplicants:
        return _MetricConfig.applicants(
          title: 'All Applicants',
          applicantsBuilder: (JobController controller) => controller.applicants,
        );
      case shortlisted:
        return _MetricConfig.applicants(
          title: 'Shortlisted Candidates',
          applicantsBuilder: (JobController controller) => controller
              .applicants
              .where((ApplicantModel item) => item.status == 'Shortlisted')
              .toList(),
        );
      case totalJobs:
      default:
        return _MetricConfig.jobs(
          title: 'Total Jobs Posted',
          jobsBuilder: (JobController controller) => controller.activeJobs,
        );
    }
  }

  Future<void> _confirmDeleteJob(JobModel job) async {
    final bool? shouldDelete = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Job'),
        content: Text('Delete "${job.title}" from posted jobs?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true) {
      controller.deleteJob(job.id);
      Get.snackbar('Deleted', 'Job removed successfully');
    }
  }

  Future<void> _confirmDeleteApplicant(ApplicantModel applicant) async {
    final bool? shouldDelete = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Applicant'),
        content: Text('Delete "${applicant.name}" from applications?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true) {
      controller.deleteApplicant(applicant.id);
      Get.snackbar('Deleted', 'Applicant removed successfully');
    }
  }
}

class _MetricConfig {
  _MetricConfig.jobs({
    required this.title,
    required this.jobsBuilder,
  })  : type = _MetricType.jobs,
        applicantsBuilder = _noApplicants;

  _MetricConfig.applicants({
    required this.title,
    required this.applicantsBuilder,
  })  : type = _MetricType.applicants,
        jobsBuilder = _noJobs;

  final String title;
  final _MetricType type;
  final List<JobModel> Function(JobController controller) jobsBuilder;
  final List<ApplicantModel> Function(JobController controller) applicantsBuilder;

  static List<JobModel> _noJobs(JobController _) => <JobModel>[];
  static List<ApplicantModel> _noApplicants(JobController _) =>
      <ApplicantModel>[];
}

enum _MetricType { jobs, applicants }
