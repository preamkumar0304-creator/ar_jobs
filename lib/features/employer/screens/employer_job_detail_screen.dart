import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/job_model.dart';

class EmployerJobDetailScreen extends StatelessWidget {
  const EmployerJobDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final JobModel job = Get.arguments as JobModel;

    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              job.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text('${job.location} • ${job.jobType}'),
            const SizedBox(height: 6),
            Text(
              job.salaryRange,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('Status: ${job.status}'),
            if (job.roleCategory.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                'Role Category: ${job.roleCategory}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 14),
            const Text(
              'Skills',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: job.skills
                  .map((String skill) => Chip(label: Text(skill)))
                  .toList(),
            ),
            const SizedBox(height: 14),
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(job.description),
            const SizedBox(height: 14),
            const Text(
              'Responsibilities',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(job.responsibilities),
            const SizedBox(height: 14),
            const Text(
              'Requirements',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(job.requirements),
            const SizedBox(height: 14),
            Text('Experience Required: ${job.experienceRequired}'),
            Text('Vacancies: ${job.vacancies}'),
            Text('Salary Min: INR ${job.salaryMin}'),
            Text('Salary Max: INR ${job.salaryMax}'),
          ],
        ),
      ),
    );
  }
}
