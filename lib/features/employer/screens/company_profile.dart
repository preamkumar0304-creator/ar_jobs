import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../widgets/info_card.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/company_controller.dart';
import '../controllers/job_controller.dart';

class CompanyPublicProfileScreen extends StatelessWidget {
  CompanyPublicProfileScreen({super.key});

  final CompanyController companyController = Get.find<CompanyController>();
  final JobController jobController = Get.find<JobController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Company Public Profile')),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.padding),
        child: ListView(
          children: <Widget>[
            Obx(
              () => InfoCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CircleAvatar(
                      radius: 26,
                      child: Icon(Icons.apartment_rounded),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  companyController.companyNameController.text
                                          .trim()
                                          .isEmpty
                                      ? 'Your Company'
                                      : companyController.companyNameController.text
                                            .trim(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              if (subscriptionController.isCompanyVerified)
                                const Icon(
                                  Icons.verified,
                                  color: Colors.blue,
                                  size: 18,
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            companyController.descriptionController.text
                                    .trim()
                                    .isEmpty
                                ? 'No company description available yet.'
                                : companyController.descriptionController.text
                                      .trim(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Row(
                children: <Widget>[
                  Expanded(
                    child: InfoCard(
                      child: Column(
                        children: <Widget>[
                          Text(
                            '${jobController.openJobs.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          const Text('Open Jobs'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InfoCard(
                      child: Column(
                        children: <Widget>[
                          Text(
                            '${jobController.totalApplicants}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          const Text('Applicants'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text('Open Jobs', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Obx(
              () => Column(
                children: jobController.openJobs
                    .map(
                      (job) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InfoCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                job.title,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text('${job.location} • ${job.jobType}'),
                              const SizedBox(height: 4),
                              Text(job.salaryRange),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
