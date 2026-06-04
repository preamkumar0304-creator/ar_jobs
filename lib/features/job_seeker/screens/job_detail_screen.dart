import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/job_model.dart';
import '../../../features/subscription/controllers/subscription_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/info_card.dart';
import '../../../widgets/primary_button.dart';

class JobDetailScreen extends StatelessWidget {
  JobDetailScreen({super.key});

  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  @override
  Widget build(BuildContext context) {
    final JobModel job = Get.arguments as JobModel;

    return Scaffold(
      appBar: AppBar(title: Text(job.title)),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    InfoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            job.company,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.location_on_outlined,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Expanded(child: Text(job.location)),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 18,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  job.salaryRange,
                                  style: const TextStyle(
                                    color: Color(0xFF0B9B57),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            job.jobType,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Job Description',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    InfoCard(
                      child: Text(
                        job.description,
                        style: const TextStyle(height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Skills Required',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: job.skills
                          .map(
                            (String skill) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECEBFF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                skill,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => PrimaryButton(
                text: subscriptionController.canApply
                    ? 'Apply Now'
                    : 'Subscribe to Apply',
                onPressed: () {
                  if (!subscriptionController.canApply) {
                    Get.toNamed(AppRoutes.subscription, arguments: job);
                    return;
                  }
                  Get.toNamed(AppRoutes.applyJob, arguments: job);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
