import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/info_card.dart';
import '../../../widgets/primary_button.dart';
import '../controllers/job_seeker_controller.dart';
import '../models/education_profile_entry_model.dart';
import '../widgets/education_summary_card.dart';
import '../widgets/profile_empty_state.dart';
import '../widgets/profile_section_card.dart';
import '../widgets/searchable_select_field.dart';
import '../widgets/skill_chip_selector.dart';

class ProfileSetupScreen extends StatelessWidget {
  ProfileSetupScreen({super.key});

  final JobSeekerController controller = Get.find<JobSeekerController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Your Profile')),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Obx(() => Text('Step ${controller.setupStep.value + 1} of 4')),
            const SizedBox(height: 8),
            Obx(
              () => LinearProgressIndicator(
                value: (controller.setupStep.value + 1) / 4,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(
                () => _buildStepContent(context, controller.setupStep.value),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Row(
                children: <Widget>[
                  if (controller.setupStep.value > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => controller.setupStep.value -= 1,
                        child: const Text('Back'),
                      ),
                    ),
                  if (controller.setupStep.value > 0) const SizedBox(width: 10),
                 Expanded(
  child: PrimaryButton(
    text: controller.setupStep.value == 1
        ? 'Save & Continue'
        : controller.setupStep.value == 3
            ? 'Finish'
            : 'Continue',

    isLoading:
        controller.setupStep.value == 3 &&
        controller.isSavingProfile.value,

    onPressed: () async {

      /// VALIDATE CURRENT STEP
      if (!controller.validateCurrentStep()) {
        Get.snackbar(
          'Incomplete',
          _stepErrorMessage(controller.setupStep.value),
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      /// MOVE TO NEXT STEP
      if (controller.setupStep.value < 3) {
        controller.setupStep.value += 1;
        return;
      }

      /// SAVE PROFILE
      await controller.saveProfile();

      Get.snackbar(
        'Success',
        'Profile saved successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );

      Get.offAllNamed(
        AppRoutes.jobSeekerShell,
      );
    },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _stepErrorMessage(int step) {
    if (step == 0) {
      return 'Please complete basic details and upload profile image';
    }
    if (step == 1) {
      return 'Add at least one valid education entry';
    }
    if (step == 2) {
      return 'Please select at least one skill';
    }
    return 'Please complete experience details and upload resume';
  }

  Widget _buildStepContent(BuildContext context, int step) {
    switch (step) {
      case 0:
        return _basicInfoStep(context);
      case 1:
        return _educationStep();
      case 2:
        return _skillsStep();
      default:
        return _experienceStep();
    }
  }

  Widget _basicInfoStep(BuildContext context) {
    return Form(
      key: controller.basicInfoFormKey,
      child: ListView(
        children: <Widget>[
          Obx(
            () => Center(
              child: GestureDetector(
                onTap: controller.pickProfileImage,
                child: CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.inputBackground,
                  backgroundImage: controller.profileImagePath.value.isEmpty
                      ? null
                      : _profileImageProvider(
                          controller.profileImagePath.value,
                        ),
                  child: controller.profileImagePath.value.isEmpty
                      ? const Icon(Icons.person_rounded, size: 36)
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: controller.pickProfileImage,
            child: const Text('Upload Profile Image'),
          ),
          const SizedBox(height: 8),
          AppTextField(
            controller: controller.nameController,
            label: 'Full Name',
            validator: (String? value) =>
                Validators.required(value, field: 'Name'),
          ),
          const SizedBox(height: 12),
          _autocompleteField(
            label: 'Location',
            hint: 'Search city',
            textController: controller.locationController,
            focusNode: controller.locationFocusNode,
            suggestionsBuilder: controller.locationSuggestions,
            validator: (String? value) =>
                Validators.required(value, field: 'Location'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: controller.dobController,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: InputDecoration(
              labelText: 'Date of Birth',
              hintText: 'DD/MM/YYYY',
              suffixIcon: IconButton(
                onPressed: () => controller.pickDobDate(context),
                icon: const Icon(Icons.calendar_month_rounded),
              ),
            ),
            validator: _dobValidator,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          ),
        ],
      ),
    );
  }

  Widget _educationStep() {
    return ListView(
      children: <Widget>[
        ProfileSectionCard(
          child: Form(
            key: controller.educationFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Education Details',
                  style: Get.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                SearchableSelectField(
                  label: 'Education Type',
                  controller: controller.educationTypeController,
                  options: controller.supportedEducationTypes,
                  onSelected: controller.setEducationTypeByLabel,
                  validator: (String? value) =>
                      Validators.required(value, field: 'Education Type'),
                ),
                const SizedBox(height: 12),
                Obx(
                  () {
                    final EducationType selectedType =
                        controller.selectedEducationType.value;
                    final int draftVersion =
                        controller.educationDraftVersion.value;
                    final List<EducationFieldDefinition> activeFields =
                        controller.activeEducationFields;

                    return AnimatedSize(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeInOut,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Column(
                          key: ValueKey<String>(selectedType.label),
                          children:
                              activeFields
                                  .map(
                                    (EducationFieldDefinition field) =>
                                        _educationFieldWidget(
                                          field,
                                          draftVersion,
                                        ),
                                  )
                                  .toList(),
                        ),
                      ),
                    );
                  },
                ),
                Obx(
                  () =>
                      controller.selectedEducationType.value ==
                          EducationType.sslc
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const SizedBox(height: 8),
                            const Text(
                              'Preferred Job Type',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: SkillCatalog.preferredJobTypesForSchool
                                  .map(
                                    (String option) => ChoiceChip(
                                      label: Text(option),
                                      selected:
                                          controller
                                              .selectedPreferredJobType
                                              .value ==
                                          option,
                                      onSelected: (_) => controller
                                          .setPreferredJobType(option),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 14),
                Obx(
                  () => PrimaryButton(
                    text: controller.editingEducationIndex.value >= 0
                        ? 'Update Education'
                        : 'Add Education',
                    onPressed: () {
                      final bool success = controller
                          .addOrUpdateEducationEntry();
                      if (!success) {
                        Get.snackbar(
                          'Missing Details',
                          'Please fill required fields and preferred job type',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }
                      Get.snackbar(
                        'Saved',
                        'Education entry saved',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => controller.educationEntries.isEmpty
              ? const ProfileEmptyState(
                  title: 'No Education Added',
                  message:
                      'Add one or more education entries to unlock relevant skills and jobs.',
                  icon: Icons.school_outlined,
                )
              : Column(
                  children: controller.educationEntries
                      .asMap()
                      .entries
                      .map(
                        (MapEntry<int, EducationProfileEntry> item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: EducationSummaryCard(
                            entry: item.value,
                            onEdit: () =>
                                controller.editEducationEntry(item.key),
                            onDelete: () =>
                                controller.removeEducationEntry(item.key),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _educationFieldWidget(
    EducationFieldDefinition field,
    int draftVersion,
  ) {
    final TextEditingController fieldController = controller
        .educationControllerFor(field.key);

    final bool isDepartmentSelection =
        field.key == 'major' &&
        (controller.selectedEducationType.value == EducationType.ugDegree ||
            controller.selectedEducationType.value == EducationType.pgDegree);

    final bool searchable =
        field.inputType == EducationFieldInputType.year || field.searchable;

    if (field.inputType == EducationFieldInputType.dropdown ||
        searchable ||
        isDepartmentSelection) {
      final List<String> options = isDepartmentSelection
          ? controller.departmentOptionsForSelectedDegree
          : field.inputType == EducationFieldInputType.year
          ? controller.yearOfPassingOptions
          : field.options;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SearchableSelectField(
          key: isDepartmentSelection
              ? ValueKey<String>('${field.key}-$draftVersion')
              : ValueKey<String>(field.key),
          label: isDepartmentSelection ? 'Department' : field.label,
          controller: fieldController,
          options: options,
          hint: isDepartmentSelection && options.isEmpty
              ? 'Select Degree Type first'
              : null,
          onSelected: (String value) =>
              controller.setEducationFieldValue(field.key, value),
          validator: (String? value) =>
              controller.validateEducationField(field, value),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppTextField(
        controller: fieldController,
        label: field.label,
        keyboardType: field.inputType == EducationFieldInputType.numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        validator: (String? value) =>
            controller.validateEducationField(field, value),
        onChanged: (String value) =>
            controller.setEducationFieldValue(field.key, value),
      ),
    );
  }

  Widget _skillsStep() {
    return ListView(
      children: <Widget>[
        ProfileSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Suggested Skills',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: controller.skillSearchController,
                label: 'Search and add skill',
                hint: 'Type a skill and tap add',
                suffixIcon: IconButton(
                  onPressed: controller.addSkillFromInput,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: SkillChipSelector(
                    key: ValueKey<int>(
                      controller.filteredSkillSuggestions.length,
                    ),
                    options: controller.filteredSkillSuggestions,
                    selectedValues: controller.selectedSkills,
                    icon: Icons.workspace_premium_rounded,
                    onToggle: controller.toggleSkill,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: controller.otherSkillController,
                label: 'Other Skill',
                hint: 'Add custom skill',
                suffixIcon: IconButton(
                  onPressed: controller.addOtherSkill,
                  icon: const Icon(Icons.add_rounded),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Obx(
          () => controller.selectedSkills.isEmpty
              ? const ProfileEmptyState(
                  title: 'No Skills Selected',
                  message:
                      'Select skills to get better matching jobs and recommendations.',
                  icon: Icons.psychology_alt_outlined,
                )
              : ProfileSectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Selected Skills',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: controller.selectedSkills
                            .map(
                              (String skill) => InputChip(
                                label: Text(skill),
                                selected: true,
                                onDeleted: () => controller.toggleSkill(skill),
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
          () => ProfileSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Recommended Job Roles',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                controller.recommendedJobRoles.isEmpty
                    ? const Text('Add education and skills to see suggestions')
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: controller.recommendedJobRoles
                            .map(
                              (String role) => Chip(
                                avatar: const Icon(
                                  Icons.work_outline_rounded,
                                  size: 16,
                                ),
                                label: Text(role),
                              ),
                            )
                            .toList(),
                      ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _experienceStep() {
    return Form(
      key: controller.experienceFormKey,
      child: ListView(
        children: <Widget>[
          const Text(
            'Experience Type',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Obx(
            () => SegmentedButton<bool>(
              segments: const <ButtonSegment<bool>>[
                ButtonSegment<bool>(value: true, label: Text('Fresher')),
                ButtonSegment<bool>(value: false, label: Text('Experienced')),
              ],
              selected: <bool>{controller.isFresher.value},
              onSelectionChanged: (Set<bool> values) {
                controller.isFresher.value = values.first;
              },
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => controller.isFresher.value
                ? const SizedBox.shrink()
                : Column(
                    children: <Widget>[
                      AppTextField(
                        controller: controller.companyController,
                        label: 'Company Name',
                        validator: (String? value) {
                          if (controller.isFresher.value) {
                            return null;
                          }
                          return Validators.required(
                            value,
                            field: 'Company Name',
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: controller.roleController,
                        label: 'Role',
                        validator: (String? value) {
                          if (controller.isFresher.value) {
                            return null;
                          }
                          return Validators.required(value, field: 'Role');
                        },
                      ),
                      const SizedBox(height: 12),
                      SearchableSelectField(
                        controller: controller.yearsController,
                        label: 'Experience',
                        options: controller.experienceYearOptions,
                        onSelected: (String value) {
                          controller.yearsController.text = value;
                        },
                        validator: (String? value) {
                          if (controller.isFresher.value) {
                            return null;
                          }
                          return Validators.required(
                            value,
                            field: 'Experience',
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: controller.currentCtcController,
                        label: 'Current CTC / Annual CTC',
                        hint: 'e.g. 4.5 LPA',
                        validator: (String? value) {
                          if (controller.isFresher.value) {
                            return null;
                          }
                          return Validators.required(
                            value,
                            field: 'Current CTC',
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: controller.experienceNotesController,
                        label: 'Experience Details (Optional)',
                        hint: 'Key projects, achievements, responsibilities',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => InfoCard(
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.workspace_premium_outlined),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  controller
                                          .experienceCertificatePath
                                          .value
                                          .isEmpty
                                      ? 'Experience Certificate (Optional)'
                                      : controller
                                            .experienceCertificatePath
                                            .value
                                            .split('\\')
                                            .last,
                                ),
                              ),
                              TextButton(
                                onPressed: controller.pickExperienceCertificate,
                                child: Text(
                                  controller
                                          .experienceCertificatePath
                                          .value
                                          .isEmpty
                                      ? 'Upload'
                                      : 'Change',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
          ),
          Obx(
            () => InfoCard(
              child: Row(
                children: <Widget>[
                  const Icon(Icons.picture_as_pdf_rounded),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      controller.resumePath.value.isEmpty
                          ? 'Resume PDF not uploaded'
                          : controller.resumePath.value.split('\\').last,
                    ),
                  ),
                  TextButton(
                    onPressed: controller.pickResume,
                    child: Text(
                      controller.resumePath.value.isEmpty ? 'Upload' : 'Change',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _dobValidator(String? value) {
    final String? required = Validators.required(value, field: 'DOB');
    if (required != null) {
      return required;
    }
    final String normalized = value!.trim();
    if (!RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(normalized)) {
      return 'Use DD/MM/YYYY format';
    }
    try {
      final DateTime parsed = DateFormat('dd/MM/yyyy').parseStrict(normalized);
      if (parsed.isAfter(DateTime.now())) {
        return 'DOB cannot be a future date';
      }
    } catch (_) {
      return 'Enter a valid date';
    }
    return null;
  }

  ImageProvider<Object> _profileImageProvider(String path) {
    if (path.startsWith('http')) {
      return NetworkImage(path);
    }
    return FileImage(File(path));
  }

  Widget _autocompleteField({
    required String label,
    required String hint,
    required TextEditingController textController,
    required FocusNode focusNode,
    required Iterable<String> Function(String) suggestionsBuilder,
    required String? Function(String?) validator,
  }) {
    return RawAutocomplete<String>(
      textEditingController: textController,
      focusNode: focusNode,
      optionsBuilder: (TextEditingValue value) =>
          suggestionsBuilder(value.text),
      onSelected: (String value) => textController.text = value,
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController controller,
            FocusNode focus,
            VoidCallback onFieldSubmitted,
          ) {
            return TextFormField(
              controller: controller,
              focusNode: focus,
              validator: validator,
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
              ),
            );
          },
      optionsViewBuilder:
          (
            BuildContext context,
            AutocompleteOnSelected<String> onSelected,
            Iterable<String> options,
          ) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  margin: const EdgeInsets.only(top: 8),
                  constraints: const BoxConstraints(maxHeight: 220),
                  width: MediaQuery.of(context).size.width - 32,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String option = options.elementAt(index);
                      return ListTile(
                        dense: true,
                        title: Text(option),
                        onTap: () => onSelected(option),
                      );
                    },
                  ),
                ),
              ),
            );
          },
    );
  }
}
