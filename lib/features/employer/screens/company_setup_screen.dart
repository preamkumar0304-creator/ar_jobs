import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/info_card.dart';
import '../../../widgets/primary_button.dart';
import '../controllers/company_controller.dart';

class CompanySetupScreen extends StatelessWidget {
  CompanySetupScreen({super.key});

  final CompanyController controller = Get.find<CompanyController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Company Profile Setup')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.padding),
          child: Column(
            children: <Widget>[
              Obx(
                () => InfoCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Step ${controller.setupStep.value + 1} of 4',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: controller.profileStrength.value / 100,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Profile strength: ${controller.profileStrength.value}%',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Obx(
                  () => IndexedStack(
                    index: controller.setupStep.value,
                    children: <Widget>[
                      _basicStep(),
                      _detailsStep(),
                      _contactStep(),
                      _extrasStep(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => Row(
                  children: <Widget>[
                    if (controller.setupStep.value > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: controller.previousStep,
                          child: const Text('Back'),
                        ),
                      ),
                    if (controller.setupStep.value > 0)
                      const SizedBox(width: 10),
                    Expanded(
                      child: PrimaryButton(
                        text: controller.setupStep.value == 3
                            ? 'Save & Continue'
                            : 'Next',
                        onPressed: () async {
                          if (controller.setupStep.value == 3) {
                            if (!controller.validateCurrentStep()) {
                              Get.snackbar(
                                'Incomplete',
                                'Please fill all required fields',
                              );
                              return;
                            }
                            await controller.saveProfile();
                            Get.offAllNamed(AppRoutes.employerShell);
                            return;
                          }
                          controller.nextStep();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _basicStep() {
    return SingleChildScrollView(
      child: Form(
        key: controller.basicFormKey,
        child: Column(
          children: <Widget>[
            AppTextField(
              controller: controller.companyNameController,
              label: 'Company Name',
              prefixIcon: const Icon(Icons.business_outlined),
              validator: (String? value) =>
                  Validators.required(value, field: 'Company name'),
            ),
            const SizedBox(height: 10),
            Obx(
              () => InfoCard(
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.image_outlined),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        controller.logoPath.value.isEmpty
                            ? 'Upload company logo'
                            : controller.logoPath.value.split('\\').last,
                      ),
                    ),
                    TextButton(
                      onPressed: controller.pickLogo,
                      child: Text(
                        controller.logoPath.value.isEmpty ? 'Pick' : 'Change',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedIndustry.value,
                decoration: const InputDecoration(
                  labelText: 'Industry Type',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: controller.industryTypes
                    .map(
                      (String item) =>
                          DropdownMenuItem<String>(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (String? value) =>
                    controller.selectedIndustry.value = value,
                validator: (String? value) =>
                    value == null ? 'Industry type is required' : null,
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedCompanyType.value,
                decoration: const InputDecoration(
                  labelText: 'Company Type',
                  prefixIcon: Icon(Icons.apartment_outlined),
                ),
                items: controller.companyTypes
                    .map(
                      (String item) =>
                          DropdownMenuItem<String>(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (String? value) =>
                    controller.selectedCompanyType.value = value,
                validator: (String? value) =>
                    value == null ? 'Company type is required' : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailsStep() {
    return SingleChildScrollView(
      child: Form(
        key: controller.detailsFormKey,
        child: Column(
          children: <Widget>[
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedYear.value,
                decoration: const InputDecoration(
                  labelText: 'Year of Establishment',
                  prefixIcon: Icon(Icons.calendar_month_outlined),
                ),
                items: controller.establishmentYears
                    .map(
                      (String item) =>
                          DropdownMenuItem<String>(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (String? value) => controller.selectedYear.value = value,
                validator: (String? value) =>
                    value == null ? 'Year is required' : null,
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedEmployeeCount.value,
                decoration: const InputDecoration(
                  labelText: 'Number of Employees',
                  prefixIcon: Icon(Icons.groups_outlined),
                ),
                items: controller.employeeCountOptions
                    .map(
                      (String item) =>
                          DropdownMenuItem<String>(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (String? value) =>
                    controller.selectedEmployeeCount.value = value,
                validator: (String? value) =>
                    value == null ? 'Employee range is required' : null,
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedRevenue.value,
                decoration: const InputDecoration(
                  labelText: 'Annual Revenue',
                  prefixIcon: Icon(Icons.currency_rupee_outlined),
                ),
                items: controller.annualRevenueOptions
                    .map(
                      (String item) =>
                          DropdownMenuItem<String>(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (String? value) =>
                    controller.selectedRevenue.value = value,
                validator: (String? value) =>
                    value == null ? 'Revenue range is required' : null,
              ),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: controller.websiteController,
              label: 'Company Website',
              prefixIcon: const Icon(Icons.public_outlined),
              validator: (String? value) =>
                  Validators.required(value, field: 'Company website'),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: controller.descriptionController,
              label: 'Company Description',
              maxLines: 5,
              prefixIcon: const Icon(Icons.description_outlined),
              validator: (String? value) =>
                  Validators.required(value, field: 'Company description'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contactStep() {
    return SingleChildScrollView(
      child: Form(
        key: controller.contactFormKey,
        child: Column(
          children: <Widget>[
            Autocomplete<String>(
              initialValue: TextEditingValue(
                text: controller.locationController.text,
              ),
              optionsBuilder: (TextEditingValue value) =>
                  controller.citySuggestions(value.text),
              onSelected: (String city) => controller.locationController.text = city,
              fieldViewBuilder: (
                BuildContext context,
                TextEditingController textController,
                FocusNode focusNode,
                VoidCallback onFieldSubmitted,
              ) {
                return TextFormField(
                  controller: textController,
                  focusNode: focusNode,
                  onChanged: (String value) {
                    controller.locationController.text = value;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Head Office Location',
                    hintText: 'Search city',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  validator: (String? value) =>
                      Validators.required(value, field: 'Head office location'),
                );
              },
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: controller.hrNameController,
              label: 'HR Name',
              prefixIcon: const Icon(Icons.person_outline),
              validator: (String? value) =>
                  Validators.required(value, field: 'HR name'),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: controller.hrEmailController,
              label: 'HR Email',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.alternate_email_outlined),
              validator: Validators.email,
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: controller.hrPhoneController,
              label: 'HR Phone Number',
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(Icons.phone_outlined),
              validator: Validators.phone,
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: controller.gstController,
              label: 'GST Number (optional)',
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: controller.cinController,
              label: 'CIN Number (optional)',
              prefixIcon: const Icon(Icons.verified_user_outlined),
            ),
          ],
        ),
      ),
    );
  }

  Widget _extrasStep() {
    return SingleChildScrollView(
      child: Form(
        key: controller.extrasFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedWorkType.value,
                decoration: const InputDecoration(
                  labelText: 'Work Type',
                  prefixIcon: Icon(Icons.work_history_outlined),
                ),
                items: controller.workTypeOptions
                    .map(
                      (String item) =>
                          DropdownMenuItem<String>(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (String? value) =>
                    controller.selectedWorkType.value = value,
                validator: (String? value) =>
                    value == null ? 'Work type is required' : null,
              ),
            ),
            const SizedBox(height: 12),
            const Text('Benefits', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.benefitOptions
                    .map(
                      (String benefit) => FilterChip(
                        label: Text(benefit),
                        selected: controller.selectedBenefits.contains(benefit),
                        onSelected: (_) => controller.toggleBenefit(benefit),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(Icons.photo_library_outlined),
                        const SizedBox(width: 8),
                        Text(
                          'Office Images (${controller.officeImagePaths.length})',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: controller.pickOfficeImages,
                          child: const Text('Upload'),
                        ),
                      ],
                    ),
                    if (controller.officeImagePaths.isNotEmpty)
                      ...controller.officeImagePaths
                          .take(3)
                          .map((String path) => Text(path.split('\\').last)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
