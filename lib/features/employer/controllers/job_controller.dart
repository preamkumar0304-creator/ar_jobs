import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/validators.dart';
import '../../../data/models/applicant_model.dart';
import '../../../data/models/job_model.dart';
import '../../../data/services/dummy_data_service.dart';
import '../../../data/services/local_storage_service.dart';
import '../../subscription/controllers/subscription_controller.dart';
import 'company_controller.dart';

enum JobSubmitResult {
  success,
  invalidForm,
  missingPlan,
  limitReached,
  premiumRequired,
}

class JobController extends GetxController {
  final LocalStorageService _storage = LocalStorageService.instance;
  final SubscriptionController _subscriptionController =
      Get.find<SubscriptionController>();
  final CompanyController _companyController = Get.find<CompanyController>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController roleCategoryController = TextEditingController();
  final TextEditingController vacanciesController = TextEditingController();
  final TextEditingController salaryMinController = TextEditingController();
  final TextEditingController salaryMaxController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController skillInputController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController responsibilitiesController =
      TextEditingController();
  final TextEditingController requirementsController = TextEditingController();

  final RxList<JobModel> postedJobs = <JobModel>[].obs;
  final RxList<ApplicantModel> applicants = <ApplicantModel>[].obs;

  final RxString applicantTab = 'All'.obs;
  final RxList<String> requiredSkills = <String>[].obs;
  final RxnString selectedJobType = RxnString();
  final RxnString selectedExperience = RxnString();
  final RxBool highlightJob = false.obs;

  final RxnString editingJobId = RxnString();

  final List<String> jobTypes = const <String>[
    'Full-time',
    'Part-time',
    'Internship',
    'Contract',
  ];

  final List<String> experienceOptions = const <String>[
    'Fresher',
    '1-2 years',
    '3-5 years',
    '5+ years',
  ];

  bool get isEditing => editingJobId.value != null;

  int get totalJobsPosted => postedJobs.where((JobModel e) => !e.isDraft).length;

  int get activeJobsCount =>
      postedJobs.where((JobModel e) => !e.isDraft && e.isActive).length;

  int get totalApplicants => applicants.length;

  int get shortlistedCount =>
      applicants.where((ApplicantModel e) => e.status == 'Shortlisted').length;

  List<JobModel> get activeJobs =>
      postedJobs.where((JobModel e) => !e.isDraft).toList();

  List<JobModel> get openJobs =>
      postedJobs.where((JobModel e) => !e.isDraft && e.isActive).toList();

  List<ApplicantModel> get recentApplications => applicants.take(5).toList();

  List<ApplicantModel> get filteredApplicants {
    if (applicantTab.value == 'All') {
      return applicants;
    }
    return applicants
        .where((ApplicantModel e) => e.status == applicantTab.value)
        .toList();
  }

  void setApplicantTab(String tab) => applicantTab.value = tab;

  void shortlist(ApplicantModel applicant) {
    applicant.status = 'Shortlisted';
    applicants.refresh();
  }

  void reject(ApplicantModel applicant) {
    applicant.status = 'Rejected';
    applicants.refresh();
  }

  void removeFromShortlist(ApplicantModel applicant) {
    if (applicant.status == 'Shortlisted') {
      applicant.status = 'Applied';
      applicants.refresh();
    }
  }

  void deleteApplicant(String applicantId) {
    applicants.removeWhere((ApplicantModel e) => e.id == applicantId);
    applicants.refresh();
  }

  void addSkillFromInput() {
    final String value = skillInputController.text.trim();
    if (value.isEmpty) {
      return;
    }
    if (!requiredSkills.contains(value)) {
      requiredSkills.add(value);
    }
    skillInputController.clear();
  }

  void removeSkill(String value) {
    requiredSkills.remove(value);
  }

  void toggleHighlight(bool value) {
    highlightJob.value = value;
  }

  String? validateVacancies(String? value) {
    final String? required = Validators.required(value, field: 'Vacancies');
    if (required != null) {
      return required;
    }
    final int? parsed = int.tryParse(value!.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid vacancy count';
    }
    return null;
  }

  String? validateSalary(String? value, {required String fieldName}) {
    final String? required = Validators.required(value, field: fieldName);
    if (required != null) {
      return required;
    }
    final int? parsed = int.tryParse(value!.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid amount';
    }
    return null;
  }

  bool _validateForm(GlobalKey<FormState> formKey) {
    final bool base = formKey.currentState?.validate() ?? false;
    if (!base) {
      return false;
    }
    if (selectedJobType.value == null || selectedExperience.value == null) {
      return false;
    }
    if (requiredSkills.isEmpty) {
      return false;
    }
    final int min = int.tryParse(salaryMinController.text.trim()) ?? 0;
    final int max = int.tryParse(salaryMaxController.text.trim()) ?? 0;
    if (min <= 0 || max <= 0 || min > max) {
      return false;
    }
    return true;
  }

  JobSubmitResult saveDraft() {
    if (titleController.text.trim().isEmpty) {
      return JobSubmitResult.invalidForm;
    }
    final JobModel job = _buildFromForm(isDraft: true, status: 'Draft');
    _upsertJob(job);
    _persistJobs();
    clearForm();
    return JobSubmitResult.success;
  }

  Future<JobSubmitResult> submitJob({
    required GlobalKey<FormState> formKey,
  }) async {
    if (!_validateForm(formKey)) {
      return JobSubmitResult.invalidForm;
    }
    if (!_subscriptionController.hasEmployerPlan) {
      return JobSubmitResult.missingPlan;
    }
    if (!_subscriptionController.canPostJob) {
      return JobSubmitResult.limitReached;
    }
    if (highlightJob.value && !_subscriptionController.isEmployerPremium) {
      return JobSubmitResult.premiumRequired;
    }

    final JobModel job = _buildFromForm(
      isDraft: false,
      status: 'Active',
      verified: _subscriptionController.isCompanyVerified,
    );

    _upsertJob(job);
    await _subscriptionController.consumeEmployerPost();
    await _persistJobs();
    clearForm();
    return JobSubmitResult.success;
  }

  JobModel _buildFromForm({
    required bool isDraft,
    required String status,
    bool? verified,
  }) {
    final int min = int.tryParse(salaryMinController.text.trim()) ?? 0;
    final int max = int.tryParse(salaryMaxController.text.trim()) ?? 0;
    final String displaySalary =
        'INR ${_formatCurrency(min)} - INR ${_formatCurrency(max)} / year';

    return JobModel(
      id: editingJobId.value ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      company: _companyController.companyName ?? 'Your Company',
      location: locationController.text.trim(),
      salaryRange: displaySalary,
      jobType: selectedJobType.value ?? '',
      description: descriptionController.text.trim(),
      skills: requiredSkills.toList(),
      roleCategory: roleCategoryController.text.trim(),
      experienceRequired: selectedExperience.value ?? '',
      vacancies: int.tryParse(vacanciesController.text.trim()) ?? 1,
      salaryMin: min,
      salaryMax: max,
      responsibilities: responsibilitiesController.text.trim(),
      requirements: requirementsController.text.trim(),
      status: status,
      isDraft: isDraft,
      isHighlighted: highlightJob.value,
      isCompanyVerified: verified ?? _subscriptionController.isCompanyVerified,
      isNew: !isEditing,
    );
  }

  String _formatCurrency(int value) {
    final String digits = value.toString();
    if (digits.length <= 3) {
      return digits;
    }
    final String lastThree = digits.substring(digits.length - 3);
    String remaining = digits.substring(0, digits.length - 3);
    final List<String> parts = <String>[];
    while (remaining.length > 2) {
      parts.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      parts.insert(0, remaining);
    }
    return '${parts.join(',')},$lastThree';
  }

  void _upsertJob(JobModel job) {
    final int index = postedJobs.indexWhere((JobModel e) => e.id == job.id);
    if (index >= 0) {
      postedJobs[index] = job;
      return;
    }
    postedJobs.insert(0, job);
  }

  void editJob(JobModel job) {
    editingJobId.value = job.id;
    titleController.text = job.title;
    roleCategoryController.text = job.roleCategory;
    selectedJobType.value = job.jobType;
    selectedExperience.value = job.experienceRequired;
    vacanciesController.text = job.vacancies.toString();
    salaryMinController.text = job.salaryMin.toString();
    salaryMaxController.text = job.salaryMax.toString();
    locationController.text = job.location;
    requiredSkills.assignAll(job.skills);
    descriptionController.text = job.description;
    responsibilitiesController.text = job.responsibilities;
    requirementsController.text = job.requirements;
    highlightJob.value = job.isHighlighted;
  }

  void clearForm() {
    editingJobId.value = null;
    titleController.clear();
    roleCategoryController.clear();
    selectedJobType.value = null;
    selectedExperience.value = null;
    vacanciesController.clear();
    salaryMinController.clear();
    salaryMaxController.clear();
    locationController.clear();
    requiredSkills.clear();
    skillInputController.clear();
    descriptionController.clear();
    responsibilitiesController.clear();
    requirementsController.clear();
    highlightJob.value = false;
  }

  void pauseJob(String jobId) {
    _updateStatus(jobId, 'Paused');
  }

  void activateJob(String jobId) {
    _updateStatus(jobId, 'Active');
  }

  void closeJob(String jobId) {
    _updateStatus(jobId, 'Closed');
  }

  void deleteJob(String jobId) {
    postedJobs.removeWhere((JobModel e) => e.id == jobId);
    postedJobs.refresh();
    _persistJobs();
  }

  void _updateStatus(String jobId, String status) {
    final int index = postedJobs.indexWhere((JobModel e) => e.id == jobId);
    if (index == -1) {
      return;
    }
    postedJobs[index] = postedJobs[index].copyWith(status: status);
    postedJobs.refresh();
    _persistJobs();
  }

  Future<void> _persistJobs() async {
    await _storage.setEmployerJobs(postedJobs.toList());
  }

  Future<void> initialize() async {
    final List<JobModel> persisted = _storage.getEmployerJobs();
    if (persisted.isNotEmpty) {
      postedJobs.assignAll(persisted);
    } else {
      postedJobs.assignAll(DummyDataService.employerJobs());
      await _persistJobs();
    }
    applicants.assignAll(DummyDataService.applicants());
  }

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  @override
  void onClose() {
    titleController.dispose();
    roleCategoryController.dispose();
    vacanciesController.dispose();
    salaryMinController.dispose();
    salaryMaxController.dispose();
    locationController.dispose();
    skillInputController.dispose();
    descriptionController.dispose();
    responsibilitiesController.dispose();
    requirementsController.dispose();
    super.onClose();
  }
}
