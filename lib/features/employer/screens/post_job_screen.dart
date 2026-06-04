
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/job_model.dart';
import '../../../routes/app_routes.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/job_controller.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final JobController controller = Get.find<JobController>();
  final SubscriptionController subscriptionController = Get.find<SubscriptionController>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final dynamic args = Get.arguments;
      if (args is JobModel) {
        controller.editJob(args);
        return;
      }
      if (!widget.embedded) {
        controller.clearForm();
        if (!subscriptionController.hasEmployerPlan) {
          Get.offNamed(AppRoutes.employerSubscription, arguments: <String, dynamic>{'redirectToPostJob': true});
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool compact = width < 380;

    final Widget body = SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 88),
          children: <Widget>[
            Row(
              children: <Widget>[
                _iconBtn(Icons.arrow_back_rounded, () {
                  if (widget.embedded) {
                    Get.snackbar('Tip', 'Use bottom navigation to switch tabs');
                    return;
                  }
                  Get.back();
                }),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Post a Job',
                        style: TextStyle(
                          fontSize: compact ? 30 : 34,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0A163A),
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Fill in the details to post your job opening.',
                        style: TextStyle(
                          color: const Color(0xFF5E6682),
                          fontSize: compact ? 12 : 13,
                        ),
                      ),
                    ],
                  ),
                ),
                _iconBtn(Icons.help_outline_rounded, () => Get.snackbar('Help', 'Fill all required fields to publish')),
              ],
            ),
            const SizedBox(height: 8),
            Obx(() => _planCard()),
            const SizedBox(height: 8),
            _fieldCard(
              icon: Icons.work_outline_rounded,
              title: 'Job Title *',
              child: _textField(
                controller: controller.titleController,
                hint: 'Enter job title',
                validator: (String? value) => Validators.required(value, field: 'Job title'),
              ),
            ),
            const SizedBox(height: 8),
            _fieldCard(
              icon: Icons.badge_outlined,
              title: 'Job Role Category *',
              child: _textField(
                controller: controller.roleCategoryController,
                hint: 'Select role category',
                validator: (String? value) => Validators.required(value, field: 'Job role category'),
              ),
            ),
            const SizedBox(height: 8),
            if (compact)
              Column(
                children: <Widget>[
                  _fieldCard(
                    icon: Icons.schedule_outlined,
                    title: 'Job Type *',
                    child: Obx(
                      () => _dropdown(
                        hint: 'Select job type',
                        value: controller.selectedJobType.value,
                        items: controller.jobTypes,
                        onChanged: (String? value) => controller.selectedJobType.value = value,
                        validator: (String? value) => value == null ? 'Required' : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _fieldCard(
                    icon: Icons.trending_up_rounded,
                    title: 'Experience Required *',
                    child: Obx(
                      () => _dropdown(
                        hint: 'Select experience',
                        value: controller.selectedExperience.value,
                        items: controller.experienceOptions,
                        onChanged: (String? value) => controller.selectedExperience.value = value,
                        validator: (String? value) => value == null ? 'Required' : null,
                      ),
                    ),
                  ),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: _fieldCard(
                      icon: Icons.schedule_outlined,
                      title: 'Job Type *',
                      child: Obx(
                        () => _dropdown(
                          hint: 'Select job type',
                          value: controller.selectedJobType.value,
                          items: controller.jobTypes,
                          onChanged: (String? value) => controller.selectedJobType.value = value,
                          validator: (String? value) => value == null ? 'Required' : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _fieldCard(
                      icon: Icons.trending_up_rounded,
                      title: 'Experience Required *',
                      child: Obx(
                        () => _dropdown(
                          hint: 'Select experience',
                          value: controller.selectedExperience.value,
                          items: controller.experienceOptions,
                          onChanged: (String? value) => controller.selectedExperience.value = value,
                          validator: (String? value) => value == null ? 'Required' : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            _fieldCard(
              icon: Icons.groups_outlined,
              title: 'Number of Vacancies *',
              child: _textField(
                controller: controller.vacanciesController,
                hint: 'Enter number of vacancies',
                keyboardType: TextInputType.number,
                validator: controller.validateVacancies,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: _fieldCard(
                    icon: Icons.currency_rupee_rounded,
                    title: 'Salary Min *',
                    child: _textField(
                      controller: controller.salaryMinController,
                      hint: 'Minimum salary',
                      keyboardType: TextInputType.number,
                      validator: (String? value) => controller.validateSalary(value, fieldName: 'Salary min'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _fieldCard(
                    icon: Icons.currency_rupee_rounded,
                    title: 'Salary Max *',
                    child: _textField(
                      controller: controller.salaryMaxController,
                      hint: 'Maximum salary',
                      keyboardType: TextInputType.number,
                      validator: (String? value) => controller.validateSalary(value, fieldName: 'Salary max'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _fieldCard(
              icon: Icons.location_on_outlined,
              title: 'Job Location *',
              child: _textField(
                controller: controller.locationController,
                hint: 'Enter job location',
                validator: (String? value) => Validators.required(value, field: 'Job location'),
              ),
            ),
            const SizedBox(height: 8),
            _fieldCard(
              icon: Icons.psychology_alt_outlined,
              title: 'Required Skills',
              subtitle: 'Add the skills required for this role.',
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _textField(controller: controller.skillInputController, hint: 'Type a skill and tap add'),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 46,
                        height: 46,
                        child: FilledButton(
                          onPressed: controller.addSkillFromInput,
                          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEDEFFF), foregroundColor: AppColors.primary),
                          child: const Icon(Icons.add_rounded),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: controller.requiredSkills
                          .map((String skill) => Chip(
                                label: Text(skill),
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () => controller.removeSkill(skill),
                                backgroundColor: const Color(0xFFEFF2FF),
                                side: BorderSide.none,
                                labelStyle: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _fieldCard(
              icon: Icons.description_outlined,
              title: 'Job Description *',
              child: _textField(
                controller: controller.descriptionController,
                hint: 'Describe this role',
                maxLines: 3,
                validator: (String? value) => Validators.required(value, field: 'Job description'),
              ),
            ),
            const SizedBox(height: 8),
            _fieldCard(
              icon: Icons.checklist_outlined,
              title: 'Responsibilities *',
              child: _textField(
                controller: controller.responsibilitiesController,
                hint: 'List responsibilities',
                maxLines: 3,
                validator: (String? value) => Validators.required(value, field: 'Responsibilities'),
              ),
            ),
            const SizedBox(height: 8),
            _fieldCard(
              icon: Icons.rule_outlined,
              title: 'Requirements *',
              child: _textField(
                controller: controller.requirementsController,
                hint: 'List requirements',
                maxLines: 3,
                validator: (String? value) => Validators.required(value, field: 'Requirements'),
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => SwitchListTile.adaptive(
                value: controller.highlightJob.value,
                onChanged: controller.toggleHighlight,
                title: const Text('Highlight Job'),
                subtitle: const Text('Premium users only'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE6E9F2))),
                tileColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      final JobSubmitResult result = controller.saveDraft();
                      if (result != JobSubmitResult.success) {
                        Get.snackbar('Invalid', 'Add at least a job title for draft');
                        return;
                      }
                      Get.snackbar('Saved', 'Job draft saved');
                    },
                    child: const Text('Save Draft'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 46,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: <Color>[AppColors.gradientStart, Color(0xFF7166FF)]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _submit,
                          child: Center(
                            child: Obx(
                              () => Text(
                                controller.isEditing ? 'Update Job' : 'Preview & Post Job',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (widget.embedded) {
      return body;
    }

    return Scaffold(backgroundColor: const Color(0xFFF3F5FB), body: body);
  }

  Widget _planCard() {
    final bool hasPlan = subscriptionController.hasEmployerPlan;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EEFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE1DBFF)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Icon(hasPlan ? Icons.verified_rounded : Icons.workspace_premium_outlined, color: hasPlan ? const Color(0xFF14995F) : const Color(0xFF5B5BEA)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hasPlan ? subscriptionController.employerPlanLabel : 'No active plan. Posting jobs requires a subscription.',
              style: const TextStyle(color: Color(0xFF1E2547), fontWeight: FontWeight.w600),
            ),
          ),
          if (!hasPlan)
            FilledButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.employerSubscription, arguments: <String, dynamic>{'redirectToPostJob': true}),
              icon: const Icon(Icons.workspace_premium_rounded, size: 18),
              label: const Text('Choose Plan'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fieldCard({
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6E9F2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: const Color(0xFFF1F4FF), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF131D40),
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF677092), fontSize: 12)),
                ],
                const SizedBox(height: 6),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        hintStyle: const TextStyle(fontSize: 13),
        fillColor: Colors.white,
        filled: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCED7F2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        hintStyle: const TextStyle(fontSize: 13),
        fillColor: Colors.white,
        filled: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCED7F2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
      items: items.map((String item) => DropdownMenuItem<String>(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE6E9F2))),
          child: Icon(icon, size: 20, color: const Color(0xFF303C67)),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final JobSubmitResult result = await controller.submitJob(formKey: _formKey);
    if (result == JobSubmitResult.success) {
      Get.snackbar('Success', 'Job saved successfully');
      if (!widget.embedded) {
        Get.back();
      }
      return;
    }
    if (result == JobSubmitResult.missingPlan) {
      Get.toNamed(AppRoutes.employerSubscription, arguments: <String, dynamic>{'redirectToPostJob': true});
      return;
    }
    if (result == JobSubmitResult.limitReached) {
      Get.snackbar('Limit Reached', 'Your plan has no remaining job posts');
      return;
    }
    if (result == JobSubmitResult.premiumRequired) {
      Get.snackbar('Premium Required', 'Upgrade to premium to highlight jobs');
      return;
    }
    Get.snackbar('Invalid', 'Please fill all required fields');
  }
}

