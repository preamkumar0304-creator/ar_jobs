import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/primary_button.dart';
import '../controllers/employer_controller.dart';

class JobDescriptionScreen extends StatelessWidget {
  JobDescriptionScreen({super.key});

  final EmployerController controller = Get.find<EmployerController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Job Description')),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.padding),
        child: Form(
          key: controller.descriptionFormKey,
          child: Column(
            children: <Widget>[
              AppTextField(
                controller: controller.descriptionController,
                label: 'Job Summary',
                maxLines: 8,
                validator: (String? v) =>
                    Validators.required(v, field: 'Job summary'),
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Post Job',
                onPressed: () {
                  final bool ok = controller.postJob();
                  if (!ok) return;
                  Get.snackbar('Success', 'Job posted successfully');
                  Get.back();
                  Get.back();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
