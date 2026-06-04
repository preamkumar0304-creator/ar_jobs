import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/job_model.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/info_card.dart';
import '../../../widgets/primary_button.dart';
import '../controllers/job_seeker_controller.dart';

class ApplyJobScreen extends StatefulWidget {
  const ApplyJobScreen({super.key});

  @override
  State<ApplyJobScreen> createState() => _ApplyJobScreenState();
}

class _ApplyJobScreenState extends State<ApplyJobScreen> {
  final JobSeekerController controller = Get.find<JobSeekerController>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController coverController = TextEditingController();
  bool isSubmitting = false;

  @override
  void dispose() {
    coverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final JobModel job = Get.arguments as JobModel;
    return Scaffold(
      appBar: AppBar(title: const Text('Apply Job')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                job.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                job.company,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Obx(
                () => InfoCard(
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDEBFF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.description_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          controller.resumePath.value.isEmpty
                              ? 'No resume selected'
                              : controller.resumePath.value.split('\\').last,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: controller.pickResume,
                        icon: Icon(
                          controller.resumePath.value.isEmpty
                              ? Icons.upload_file_rounded
                              : Icons.edit_note_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: coverController,
                maxLines: 5,
                label: 'Cover Letter',
                validator: (String? value) =>
                    Validators.required(value, field: 'Cover letter'),
              ),
              const Spacer(),
              PrimaryButton(
                text: isSubmitting ? 'Submitting...' : 'Submit Application',
                isLoading: isSubmitting,
                onPressed: () async {
                  if (isSubmitting) {
                    return;
                  }
                  if (!(formKey.currentState?.validate() ?? false)) {
                    return;
                  }
                  if (controller.resumePath.value.isEmpty) {
                    Get.snackbar(
                      'Resume Required',
                      'Please upload resume before applying',
                    );
                    return;
                  }
                  setState(() => isSubmitting = true);
                  try {
                    final bool applied = await controller.applyToJob(
                      job: job,
                      coverLetter: coverController.text.trim(),
                    );
                    if (!applied) {
                      Get.toNamed(AppRoutes.subscription, arguments: job);
                      return;
                    }
                    await _showSubmissionSuccessSplash(job);
                    if (mounted) {
                      Get.back();
                    }
                  } finally {
                    if (mounted) {
                      setState(() => isSubmitting = false);
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSubmissionSuccessSplash(JobModel job) async {
    Get.dialog<void>(
      PopScope(
        canPop: false,
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 28),
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 30,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: <Color>[
                          AppColors.gradientStart,
                          AppColors.gradientEnd,
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Application Submitted!',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0A163A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your application for ${job.title} at ${job.company} was submitted successfully.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF5E6682),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(minHeight: 6),
                ],
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (Get.isDialogOpen == true) {
      Get.back<void>();
    }
  }
}
