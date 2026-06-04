import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/applicant_model.dart';
import '../../../data/models/job_model.dart';
import '../../../data/services/dummy_data_service.dart';

class EmployerController extends GetxController {
  final RxList<JobModel> postedJobs = <JobModel>[].obs;
  final RxList<ApplicantModel> applicants = <ApplicantModel>[].obs;
  final RxString applicantTab = 'All'.obs;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController typeController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController salaryController = TextEditingController();
  final TextEditingController skillsController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final GlobalKey<FormState> postJobFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> descriptionFormKey = GlobalKey<FormState>();

  List<ApplicantModel> get filteredApplicants {
    if (applicantTab.value == 'All') {
      return applicants;
    }
    return applicants
        .where((element) => element.status == applicantTab.value)
        .toList();
  }

  int get activeJobsCount => postedJobs.length;

  int get shortlistedCount =>
      applicants.where((element) => element.status == 'Shortlisted').length;

  Future<void> initialize() async {
    postedJobs.assignAll(DummyDataService.jobs());
    applicants.assignAll(DummyDataService.applicants());
    _seedPostJobForm();
  }

  void _seedPostJobForm() {
    titleController.text = 'Flutter Developer';
    typeController.text = 'Full Time';
    locationController.text = 'Coimbatore, Tamil Nadu';
    salaryController.text = '₹ 25,000 - ₹ 40,000';
    skillsController.text = 'Flutter, Dart, REST API';
    descriptionController.text =
        'We are looking for an experienced Flutter Developer to build high-quality mobile applications.';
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

  bool canGoToDescription() {
    return postJobFormKey.currentState?.validate() ?? false;
  }

  bool postJob() {
    if (!(descriptionFormKey.currentState?.validate() ?? false)) {
      return false;
    }
    postedJobs.insert(
      0,
      JobModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: titleController.text.trim(),
        company: 'Your Company',
        location: locationController.text.trim(),
        salaryRange: '${salaryController.text.trim()} / month',
        jobType: typeController.text.trim(),
        description: descriptionController.text.trim(),
        skills: skillsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        isNew: true,
      ),
    );
    return true;
  }

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  @override
  void onClose() {
    titleController.dispose();
    typeController.dispose();
    locationController.dispose();
    salaryController.dispose();
    skillsController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
