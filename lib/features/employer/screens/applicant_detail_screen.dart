import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/applicant_model.dart';
import '../../../widgets/primary_button.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/company_controller.dart';
import '../controllers/job_controller.dart';

class ApplicantDetailScreen extends StatelessWidget {
  ApplicantDetailScreen({super.key});

  final JobController jobController = Get.find<JobController>();
  final CompanyController companyController = Get.find<CompanyController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  @override
  Widget build(BuildContext context) {
    final ApplicantModel applicant = Get.arguments as ApplicantModel;

    return Scaffold(
      appBar: AppBar(title: const Text('Applicant Details')),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    companyController.companyNameController.text.trim().isEmpty
                        ? 'Your Company'
                        : companyController.companyNameController.text.trim(),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (subscriptionController.isCompanyVerified)
                  const Icon(Icons.verified, color: Colors.blue, size: 18),
              ],
            ),
            const SizedBox(height: 10),
            Center(
              child: Column(
                children: <Widget>[
                  const CircleAvatar(
                    radius: 34,
                    child: Icon(Icons.person, size: 34),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    applicant.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(applicant.title),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(applicant.location),
            Text(applicant.email),
            Text(applicant.phone),
            const SizedBox(height: 10),
            const Text(
              'Experience',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(applicant.experience),
            const SizedBox(height: 10),
            const Text('Skills', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: applicant.skills
                  .map((String e) => Chip(label: Text(e)))
                  .toList(),
            ),
            const SizedBox(height: 10),
            const Text('Resume', style: TextStyle(fontWeight: FontWeight.w700)),
            Text(applicant.resumePath),
            TextButton.icon(
              onPressed: () => Get.snackbar('Downloading', applicant.resumePath),
              icon: const Icon(Icons.download),
              label: const Text('Download Resume'),
            ),
            const Spacer(),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      jobController.reject(applicant);
                      Get.back();
                    },
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    text: 'Shortlist',
                    onPressed: () {
                      jobController.shortlist(applicant);
                      Get.back();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
