import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/job_seeker_profile_detail_model.dart';
import '../../../widgets/info_card.dart';
import '../../../widgets/primary_button.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileScreen extends StatelessWidget {
  EditProfileScreen({super.key});

  final EditProfileController controller = Get.find<EditProfileController>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, __) async {
        final bool allowed = await controller.onBackRequested();
        if (allowed) {
          Get.back<void>();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit Profile')),
        body: Obx(() {
          if (controller.isLoading.value) {
            return _loadingSkeleton();
          }
          return Form(
            key: controller.formKey,
            child: Column(
              children: <Widget>[
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppConstants.padding),
                    children: <Widget>[
                      _headerSection(context),
                      const SizedBox(height: 12),
                      _personalSection(),
                      const SizedBox(height: 12),
                      _professionalSection(),
                      const SizedBox(height: 12),
                      _skillsSection(),
                      const SizedBox(height: 12),
                      _educationSection(),
                      const SizedBox(height: 12),
                      _experienceSection(),
                      const SizedBox(height: 12),
                      _certificationSection(),
                      const SizedBox(height: 12),
                      _socialSection(),
                      const SizedBox(height: 12),
                      _jobPreferenceSection(),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Obx(
                      () => PrimaryButton(
                        text: controller.isSaving.value
                            ? 'Saving...'
                            : 'Save Changes',
                        onPressed: controller.isSaving.value
                            ? null
                            : controller.saveProfile,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _loadingSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.padding),
      children: <Widget>[
        for (int i = 0; i < 6; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              height: i == 0 ? 220 : 120,
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
      ],
    );
  }

  Widget _headerSection(BuildContext context) {
    return Obx(
      () => InfoCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: <Widget>[
            Stack(
              children: <Widget>[
                Container(
                  height: 110,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                    image: controller.bannerImagePath.value.isNotEmpty
                        ? DecorationImage(
                            image: _profileImageProvider(
                              controller.bannerImagePath.value,
                            ),
                            fit: BoxFit.cover,
                          )
                        : null,
                    gradient: controller.bannerImagePath.value.isEmpty
                        ? const LinearGradient(
                            colors: <Color>[
                              AppColors.gradientStart,
                              AppColors.gradientEnd,
                            ],
                          )
                        : null,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: _smallIconButton(
                    icon: Icons.photo_camera_back_outlined,
                    onTap: () => _showImagePickerSheet(
                      onGallery: () =>
                          controller.pickBannerImage(useCamera: false),
                      onCamera: () =>
                          controller.pickBannerImage(useCamera: true),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Stack(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.white,
                            child: CircleAvatar(
                              radius: 32,
                              backgroundImage:
                                  controller.profileImagePath.value.isEmpty
                                  ? null
                                  : _profileImageProvider(
                                      controller.profileImagePath.value,
                                    ),
                              child: controller.profileImagePath.value.isEmpty
                                  ? const Icon(Icons.person, size: 30)
                                  : null,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: _smallIconButton(
                              icon: Icons.camera_alt_rounded,
                              onTap: () => _showImagePickerSheet(
                                onGallery: () => controller.pickProfileImage(
                                  useCamera: false,
                                ),
                                onCamera: () => controller.pickProfileImage(
                                  useCamera: true,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              runSpacing: 4,
                              children: <Widget>[
                                Text(
                                  controller.fullNameController.text
                                          .trim()
                                          .isEmpty
                                      ? 'Job Seeker'
                                      : controller.fullNameController.text
                                            .trim(),
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                if (controller.isVerified.value)
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              controller.currentJobTitleController.text
                                      .trim()
                                      .isEmpty
                                  ? 'Add your current role'
                                  : controller.currentJobTitleController.text
                                        .trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.preferredLocationController.text
                                      .trim()
                                      .isEmpty
                                  ? 'Add preferred location'
                                  : controller.preferredLocationController.text
                                        .trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.totalExperienceController.text
                                      .trim()
                                      .isEmpty
                                  ? 'Experience: Not added'
                                  : 'Experience: ${controller.totalExperienceController.text.trim()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: controller.profileCompletion.value / 100,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Profile Completion ${controller.profileCompletion.value}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Column(
                    children: <Widget>[
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: controller.pickResumeFile,
                          icon: const Icon(Icons.upload_file_rounded),
                          label: const Text('Upload Resume'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: controller.resumePath.value.isEmpty
                              ? null
                              : controller.viewResume,
                          icon: const Icon(Icons.visibility_outlined),
                          label: const Text('View Resume'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider<Object> _profileImageProvider(String path) {
    if (path.startsWith('http')) {
      return NetworkImage(path);
    }
    return FileImage(File(path));
  }

  Widget _personalSection() {
    return _sectionCard(
      title: 'Personal Information',
      child: Column(
        children: <Widget>[
          _textField(
            controller.fullNameController,
            'Full Name',
            validator: (String? value) =>
                Validators.required(value, field: 'Full Name'),
          ),
          const SizedBox(height: 10),
          _textField(
            controller.emailController,
            'Email',
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: 10),
          _textField(
            controller.phoneController,
            'Phone Number',
            keyboardType: TextInputType.phone,
            validator: Validators.phone,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue:
                controller.genderOptions.contains(
                  controller.genderController.text,
                )
                ? controller.genderController.text
                : null,
            decoration: const InputDecoration(labelText: 'Gender'),
            items: controller.genderOptions
                .map(
                  (String item) =>
                      DropdownMenuItem<String>(value: item, child: Text(item)),
                )
                .toList(),
            onChanged: (String? value) =>
                controller.genderController.text = value ?? '',
          ),
          const SizedBox(height: 10),
          _textField(controller.dobController, 'Date of Birth (DD/MM/YYYY)'),
          const SizedBox(height: 10),
          _textField(controller.currentAddressController, 'Current Address'),
          const SizedBox(height: 10),
          _textField(
            controller.preferredLocationController,
            'Preferred Location',
          ),
          const SizedBox(height: 10),
          _textField(controller.aboutMeController, 'About Me', maxLines: 4),
        ],
      ),
    );
  }

  Widget _professionalSection() {
    return _sectionCard(
      title: 'Professional Details',
      child: Column(
        children: <Widget>[
          _textField(controller.currentJobTitleController, 'Current Job Title'),
          const SizedBox(height: 10),
          _textField(controller.companyNameController, 'Company Name'),
          const SizedBox(height: 10),
          _textField(controller.totalExperienceController, 'Total Experience'),
          const SizedBox(height: 10),
          _textField(controller.currentSalaryController, 'Current Salary'),
          const SizedBox(height: 10),
          _textField(controller.expectedSalaryController, 'Expected Salary'),
          const SizedBox(height: 10),
          _textField(controller.noticePeriodController, 'Notice Period'),
          const SizedBox(height: 10),
          _textField(controller.preferredShiftController, 'Preferred Shift'),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue:
                controller.workTypeOptions.contains(
                  controller.workTypeController.text,
                )
                ? controller.workTypeController.text
                : null,
            decoration: const InputDecoration(labelText: 'Work Type'),
            items: controller.workTypeOptions
                .map(
                  (String item) =>
                      DropdownMenuItem<String>(value: item, child: Text(item)),
                )
                .toList(),
            onChanged: (String? value) =>
                controller.workTypeController.text = value ?? '',
          ),
        ],
      ),
    );
  }

  Widget _skillsSection() {
    return _sectionCard(
      title: 'Skills',
      action: Obx(() => Text('${controller.skills.length}/30')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: controller.skillSearchController,
            decoration: InputDecoration(
              labelText: 'Add Skill',
              suffixIcon: IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: () =>
                    controller.addSkill(controller.skillSearchController.text),
              ),
            ),
            onSubmitted: controller.addSkill,
          ),
          const SizedBox(height: 8),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller
                  .filteredSkillSuggestions(
                    controller.skillSearchController.text,
                  )
                  .take(8)
                  .map((String suggestion) {
                    return ActionChip(
                      label: Text(suggestion),
                      onPressed: () => controller.addSkill(suggestion),
                    );
                  })
                  .toList(),
            ),
          ),
          const SizedBox(height: 10),
          Obx(
            () => AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: controller.skills.isEmpty
                  ? const Text('No skills added yet')
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: controller.skills.map((String item) {
                        return Chip(
                          label: Text(item),
                          deleteIcon: const Icon(Icons.close_rounded, size: 18),
                          onDeleted: () => controller.removeSkill(item),
                        );
                      }).toList(),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _educationSection() {
    return _sectionCard(
      title: 'Education',
      action: IconButton(
        onPressed: _showAddEducationDialog,
        icon: const Icon(Icons.add_circle_outline_rounded),
      ),
      child: Obx(
        () => controller.educationEntries.isEmpty
            ? const Text('No education entries added')
            : Column(
                children: controller.educationEntries.asMap().entries.map((
                  MapEntry<int, EducationEntry> entry,
                ) {
                  final EducationEntry item = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InfoCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.degree),
                        subtitle: Text(
                          '${item.college}\n${item.startYear} - ${item.endYear}   ${item.grade}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () =>
                              controller.removeEducation(entry.key),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }

  Widget _experienceSection() {
    return _sectionCard(
      title: 'Experience',
      action: IconButton(
        onPressed: _showAddExperienceDialog,
        icon: const Icon(Icons.add_circle_outline_rounded),
      ),
      child: Obx(
        () => controller.experienceEntries.isEmpty
            ? const Text('No experience entries added')
            : Column(
                children: controller.experienceEntries.asMap().entries.map((
                  MapEntry<int, ExperienceEntry> entry,
                ) {
                  final ExperienceEntry item = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InfoCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${item.role} - ${item.company}'),
                        subtitle: Text(
                          '${item.duration}\n${item.description.isEmpty ? 'No description' : item.description}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () =>
                              controller.removeExperience(entry.key),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }

  Widget _certificationSection() {
    return _sectionCard(
      title: 'Certifications',
      action: IconButton(
        onPressed: _showAddCertificationDialog,
        icon: const Icon(Icons.add_circle_outline_rounded),
      ),
      child: Obx(
        () => controller.certificationEntries.isEmpty
            ? const Text('No certifications added')
            : Column(
                children: controller.certificationEntries.asMap().entries.map((
                  MapEntry<int, CertificationEntry> entry,
                ) {
                  final CertificationEntry item = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InfoCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.name),
                        subtitle: Text(
                          '${item.organization}\n${item.filePath.split('\\').last}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () =>
                              controller.removeCertification(entry.key),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }

  Widget _socialSection() {
    return _sectionCard(
      title: 'Professional Links',
      child: Column(
        children: <Widget>[
          _textField(controller.linkedInController, 'LinkedIn'),
          const SizedBox(height: 10),
          _textField(controller.githubController, 'GitHub'),
          const SizedBox(height: 10),
          _textField(controller.portfolioController, 'Portfolio'),
        ],
      ),
    );
  }

  Widget _jobPreferenceSection() {
    return _sectionCard(
      title: 'Job Preferences',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _textField(controller.expectedSalaryController, 'Expected Salary'),
          const SizedBox(height: 10),
          _textField(
            controller.preferredCategoryController,
            'Preferred Main Category',
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Preferred Locations',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAddChipDialog(
                  title: 'Add Preferred Location',
                  hint: 'Enter location',
                  onSubmit: controller.addPreferredLocation,
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.preferredLocations
                  .map(
                    (String item) => Chip(
                      label: Text(item),
                      onDeleted: () => controller.removePreferredLocation(item),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Preferred Categories',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAddChipDialog(
                  title: 'Add Preferred Category',
                  hint: 'Enter category',
                  onSubmit: controller.addPreferredCategory,
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.preferredCategories
                  .map(
                    (String item) => Chip(
                      label: Text(item),
                      onDeleted: () => controller.removePreferredCategory(item),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Immediate Joiner'),
              value: controller.immediateJoiner.value,
              onChanged: controller.updateImmediateJoiner,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    Widget? action,
    required Widget child,
  }) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (action != null) action,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _smallIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 16),
        ),
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
    );
  }

  Future<void> _showImagePickerSheet({
    required VoidCallback onGallery,
    required VoidCallback onCamera,
  }) async {
    await Get.bottomSheet<void>(
      Container(
        color: Get.theme.colorScheme.surface,
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          top: false,
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Get.back<void>();
                  onGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a Photo'),
                onTap: () {
                  Get.back<void>();
                  onCamera();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddEducationDialog() async {
    final TextEditingController degree = TextEditingController();
    final TextEditingController college = TextEditingController();
    final TextEditingController university = TextEditingController();
    final TextEditingController start = TextEditingController();
    final TextEditingController end = TextEditingController();
    final TextEditingController grade = TextEditingController();
    await Get.dialog<void>(
      AlertDialog(
        title: const Text('Add Education'),
        content: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              _textField(degree, 'Degree'),
              const SizedBox(height: 8),
              _textField(college, 'College'),
              const SizedBox(height: 8),
              _textField(university, 'University'),
              const SizedBox(height: 8),
              _textField(start, 'Start Year'),
              const SizedBox(height: 8),
              _textField(end, 'End Year'),
              const SizedBox(height: 8),
              _textField(grade, 'Grade / CGPA'),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (degree.text.trim().isEmpty) {
                return;
              }
              controller.addEducation(
                EducationEntry(
                  degree: degree.text.trim(),
                  college: college.text.trim(),
                  university: university.text.trim(),
                  startYear: start.text.trim(),
                  endYear: end.text.trim(),
                  grade: grade.text.trim(),
                ),
              );
              Get.back<void>();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddExperienceDialog() async {
    final TextEditingController company = TextEditingController();
    final TextEditingController role = TextEditingController();
    final TextEditingController duration = TextEditingController();
    final TextEditingController description = TextEditingController();
    final RxBool currentlyWorking = false.obs;
    await Get.dialog<void>(
      AlertDialog(
        title: const Text('Add Experience'),
        content: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              _textField(company, 'Company Name'),
              const SizedBox(height: 8),
              _textField(role, 'Role'),
              const SizedBox(height: 8),
              _textField(duration, 'Duration'),
              const SizedBox(height: 8),
              _textField(description, 'Description', maxLines: 3),
              const SizedBox(height: 8),
              Obx(
                () => CheckboxListTile(
                  value: currentlyWorking.value,
                  onChanged: (bool? value) =>
                      currentlyWorking.value = value ?? false,
                  title: const Text('Currently Working'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (company.text.trim().isEmpty || role.text.trim().isEmpty) {
                return;
              }
              controller.addExperience(
                ExperienceEntry(
                  company: company.text.trim(),
                  role: role.text.trim(),
                  duration: duration.text.trim(),
                  description: description.text.trim(),
                  currentlyWorking: currentlyWorking.value,
                ),
              );
              Get.back<void>();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddCertificationDialog() async {
    final TextEditingController name = TextEditingController();
    final TextEditingController org = TextEditingController();
    await Get.dialog<void>(
      AlertDialog(
        title: const Text('Add Certification'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _textField(name, 'Certificate Name'),
            const SizedBox(height: 8),
            _textField(org, 'Organization'),
          ],
        ),
        actions: <Widget>[
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (name.text.trim().isEmpty || org.text.trim().isEmpty) {
                return;
              }
              Get.back<void>();
              await controller.addCertificationFile(
                certificateName: name.text.trim(),
                organization: org.text.trim(),
              );
            },
            child: const Text('Upload & Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddChipDialog({
    required String title,
    required String hint,
    required ValueChanged<String> onSubmit,
  }) async {
    final TextEditingController valueController = TextEditingController();
    await Get.dialog<void>(
      AlertDialog(
        title: Text(title),
        content: _textField(valueController, hint),
        actions: <Widget>[
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              onSubmit(valueController.text.trim());
              Get.back<void>();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
