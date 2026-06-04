import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/models/job_seeker_profile_detail_model.dart';
import '../../../data/repositories/job_seeker_profile_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../models/education_profile_entry_model.dart';
import 'job_seeker_controller.dart';

class EditProfileController extends GetxController {
  EditProfileController({JobSeekerProfileRepository? repository})
    : _repository = repository ?? JobSeekerProfileRepository();

  final JobSeekerProfileRepository _repository;
  final JobSeekerController _jobSeekerController =
      Get.find<JobSeekerController>();
  final AuthController _authController = Get.find<AuthController>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxBool hasUnsavedChanges = false.obs;
  final RxInt profileCompletion = 0.obs;

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController currentAddressController =
      TextEditingController();
  final TextEditingController preferredLocationController =
      TextEditingController();
  final TextEditingController aboutMeController = TextEditingController();
  final TextEditingController currentJobTitleController =
      TextEditingController();
  final TextEditingController companyNameController = TextEditingController();
  final TextEditingController totalExperienceController =
      TextEditingController();
  final TextEditingController currentSalaryController = TextEditingController();
  final TextEditingController expectedSalaryController =
      TextEditingController();
  final TextEditingController noticePeriodController = TextEditingController();
  final TextEditingController preferredShiftController =
      TextEditingController();
  final TextEditingController workTypeController = TextEditingController();
  final TextEditingController preferredCategoryController =
      TextEditingController();
  final TextEditingController skillSearchController = TextEditingController();

  final TextEditingController linkedInController = TextEditingController();
  final TextEditingController githubController = TextEditingController();
  final TextEditingController portfolioController = TextEditingController();

  final RxString profileImagePath = ''.obs;
  final RxString bannerImagePath = ''.obs;
  final RxString resumePath = ''.obs;
  final RxString currentRole = 'Job Seeker'.obs;
  final RxBool isVerified = false.obs;
  final RxBool immediateJoiner = false.obs;

  final RxList<String> skills = <String>[].obs;
  final RxList<EducationEntry> educationEntries = <EducationEntry>[].obs;
  final RxList<ExperienceEntry> experienceEntries = <ExperienceEntry>[].obs;
  final RxList<CertificationEntry> certificationEntries =
      <CertificationEntry>[].obs;
  final RxList<String> preferredLocations = <String>[].obs;
  final RxList<String> preferredCategories = <String>[].obs;

  final RxInt _changeTick = 0.obs;

  final List<String> skillSuggestions = <String>[
    'Flutter',
    'Dart',
    'Firebase',
    'REST API',
    'Android',
    'iOS',
    'SQL',
    'Git',
    'Figma',
    'Java',
    'Kotlin',
    'React',
    'Node.js',
    'Communication',
    'Leadership',
  ];

  final List<String> workTypeOptions = <String>['Remote', 'Hybrid', 'Onsite'];
  final List<String> genderOptions = <String>['Male', 'Female', 'Other'];

  Worker? _autosaveWorker;
  bool _bootstrapped = false;

  @override
  void onInit() {
    super.onInit();
    _bindFormListeners();
    _autosaveWorker = debounce<int>(
      _changeTick,
      (_) => _autoSaveDraft(),
      time: const Duration(milliseconds: 800),
    );
    loadProfile();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    final JobSeekerProfileDetailModel fallback = _buildFromExistingState();
    final JobSeekerProfileDetailModel? saved = await _repository.fetchProfile();
    final String uid = saved?.uid ?? 'local-user';
    final JobSeekerProfileDetailModel? remote = await _repository
        .syncFromRemote(uid);
    final JobSeekerProfileDetailModel profile = _mergeWithFallback(
      remote ?? saved ?? fallback,
      fallback,
    );
    _applyProfile(profile);
    _bootstrapped = true;
    _recomputeCompletion();
    hasUnsavedChanges.value = false;
    isLoading.value = false;
  }

  JobSeekerProfileDetailModel _buildFromExistingState() {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    final String phone = _authController.phoneController.text.trim().isNotEmpty
        ? _authController.phoneController.text.trim()
        : (currentUser?.phoneNumber ?? '');
    final String resolvedEmail =
        currentUser?.email?.trim().isNotEmpty == true
        ? currentUser!.email!.trim()
        : 'jobseeker@arjobs.app';
    final String name = _jobSeekerController.nameController.text.trim().isEmpty
        ? ((currentUser?.displayName ?? '').trim().isNotEmpty
              ? currentUser!.displayName!.trim()
              : 'Job Seeker')
        : _jobSeekerController.nameController.text.trim();
    final List<String> copiedSkills = _jobSeekerController.selectedSkills
        .toList();
    final List<EducationEntry> copiedEducation = _jobSeekerController
        .educationEntries
        .map((item) {
          final String degree =
              item.fields['degreeType']?.trim().isNotEmpty == true
              ? item.fields['degreeType']!.trim()
              : item.type.label;
          return EducationEntry(
            degree: degree,
            college: item.fields['collegeName'] ??
                item.fields['schoolName'] ??
                item.fields['instituteName'] ??
                '',
            university: item.fields['universityName'] ??
                item.fields['major'] ??
                item.fields['stream'] ??
                item.fields['specialization'] ??
                '',
            startYear: '',
            endYear: item.fields['passedOutYear'] ?? '',
            grade: item.fields['score'] ?? '',
          );
        })
        .where((EducationEntry item) => item.degree.isNotEmpty)
        .toList();

    return JobSeekerProfileDetailModel(
      uid: currentUser?.uid ?? (phone.isEmpty ? 'local-user' : 'uid-$phone'),
      name: name,
      email: resolvedEmail,
      phone: phone,
      gender: '',
      dob: _jobSeekerController.dobController.text.trim(),
      currentRole: 'Job Seeker',
      skills: copiedSkills,
      education: copiedEducation.isNotEmpty
          ? copiedEducation
          : <EducationEntry>[
              EducationEntry(
                degree: _jobSeekerController.degreeController.text.trim(),
                college: _jobSeekerController.collegeController.text.trim(),
                university: _jobSeekerController.fieldOfStudyController.text
                    .trim(),
                startYear: '',
                endYear: _jobSeekerController.yearOfPassingController.text
                    .trim(),
                grade: '',
              ),
            ].where((EducationEntry item) => item.degree.isNotEmpty).toList(),
      experience: <ExperienceEntry>[
        ExperienceEntry(
          company: _jobSeekerController.companyController.text.trim(),
          role: _jobSeekerController.roleController.text.trim(),
          duration: _jobSeekerController.yearsController.text.trim(),
          description: '',
          currentlyWorking: false,
        ),
      ].where((ExperienceEntry item) => item.company.isNotEmpty).toList(),
      certifications: <CertificationEntry>[],
      resumePath: _jobSeekerController.resumePath.value,
      profileImagePath: _jobSeekerController.profileImagePath.value,
      bannerImagePath: '',
      preferredJobCategory: 'Software',
      location: _jobSeekerController.locationController.text.trim(),
      currentAddress: _jobSeekerController.locationController.text.trim(),
      aboutMe: 'Passionate and eager to learn.',
      currentJobTitle: _jobSeekerController.roleController.text.trim(),
      companyName: _jobSeekerController.companyController.text.trim(),
      totalExperience: _jobSeekerController.yearsController.text.trim(),
      currentSalary: '',
      expectedSalary: '',
      noticePeriod: '',
      preferredShift: 'Day',
      workType: 'Hybrid',
      isVerified: true,
      socialLinks: SocialLinks.empty(),
      jobPreference: JobPreference.empty(),
    );
  }

  JobSeekerProfileDetailModel _mergeWithFallback(
    JobSeekerProfileDetailModel primary,
    JobSeekerProfileDetailModel fallback,
  ) {
    String resolveString(String current, String backup) {
      return current.trim().isNotEmpty ? current : backup;
    }

    List<T> resolveList<T>(List<T> current, List<T> backup) {
      return current.isNotEmpty ? current : backup;
    }

    return JobSeekerProfileDetailModel(
      uid: resolveString(primary.uid, fallback.uid),
      name: resolveString(primary.name, fallback.name),
      email: resolveString(primary.email, fallback.email),
      phone: resolveString(primary.phone, fallback.phone),
      gender: resolveString(primary.gender, fallback.gender),
      dob: resolveString(primary.dob, fallback.dob),
      currentRole: resolveString(primary.currentRole, fallback.currentRole),
      skills: resolveList(primary.skills, fallback.skills),
      education: resolveList(primary.education, fallback.education),
      experience: resolveList(primary.experience, fallback.experience),
      certifications: resolveList(
        primary.certifications,
        fallback.certifications,
      ),
      resumePath: resolveString(primary.resumePath, fallback.resumePath),
      profileImagePath: resolveString(
        primary.profileImagePath,
        fallback.profileImagePath,
      ),
      bannerImagePath: resolveString(
        primary.bannerImagePath,
        fallback.bannerImagePath,
      ),
      preferredJobCategory: resolveString(
        primary.preferredJobCategory,
        fallback.preferredJobCategory,
      ),
      location: resolveString(primary.location, fallback.location),
      currentAddress: resolveString(
        primary.currentAddress,
        fallback.currentAddress,
      ),
      aboutMe: resolveString(primary.aboutMe, fallback.aboutMe),
      currentJobTitle: resolveString(
        primary.currentJobTitle,
        fallback.currentJobTitle,
      ),
      companyName: resolveString(primary.companyName, fallback.companyName),
      totalExperience: resolveString(
        primary.totalExperience,
        fallback.totalExperience,
      ),
      currentSalary: resolveString(primary.currentSalary, fallback.currentSalary),
      expectedSalary: resolveString(
        primary.expectedSalary,
        fallback.expectedSalary,
      ),
      noticePeriod: resolveString(primary.noticePeriod, fallback.noticePeriod),
      preferredShift: resolveString(
        primary.preferredShift,
        fallback.preferredShift,
      ),
      workType: resolveString(primary.workType, fallback.workType),
      isVerified: primary.isVerified || fallback.isVerified,
      socialLinks: SocialLinks(
        linkedIn: resolveString(
          primary.socialLinks.linkedIn,
          fallback.socialLinks.linkedIn,
        ),
        github: resolveString(
          primary.socialLinks.github,
          fallback.socialLinks.github,
        ),
        portfolio: resolveString(
          primary.socialLinks.portfolio,
          fallback.socialLinks.portfolio,
        ),
        website: '',
        instagram: '',
        twitter: '',
      ),
      jobPreference: JobPreference(
        expectedSalary: resolveString(
          primary.jobPreference.expectedSalary,
          fallback.jobPreference.expectedSalary,
        ),
        preferredLocations: resolveList(
          primary.jobPreference.preferredLocations,
          fallback.jobPreference.preferredLocations,
        ),
        preferredCategories: resolveList(
          primary.jobPreference.preferredCategories,
          fallback.jobPreference.preferredCategories,
        ),
        preferredJobType: resolveString(
          primary.jobPreference.preferredJobType,
          fallback.jobPreference.preferredJobType,
        ),
        immediateJoiner:
            primary.jobPreference.immediateJoiner ||
            fallback.jobPreference.immediateJoiner,
        preferredShift: resolveString(
          primary.jobPreference.preferredShift,
          fallback.jobPreference.preferredShift,
        ),
        workType: resolveString(
          primary.jobPreference.workType,
          fallback.jobPreference.workType,
        ),
      ),
    );
  }

  void _applyProfile(JobSeekerProfileDetailModel profile) {
    fullNameController.text = profile.name;
    emailController.text = profile.email;
    phoneController.text = profile.phone;
    genderController.text = profile.gender;
    dobController.text = profile.dob;
    currentAddressController.text = profile.currentAddress;
    preferredLocationController.text = profile.location;
    aboutMeController.text = profile.aboutMe;
    currentJobTitleController.text = profile.currentJobTitle;
    companyNameController.text = profile.companyName;
    totalExperienceController.text = profile.totalExperience;
    currentSalaryController.text = profile.currentSalary;
    expectedSalaryController.text = profile.expectedSalary;
    noticePeriodController.text = profile.noticePeriod;
    preferredShiftController.text = profile.preferredShift;
    workTypeController.text = profile.workType;
    preferredCategoryController.text = profile.preferredJobCategory;

    linkedInController.text = profile.socialLinks.linkedIn;
    githubController.text = profile.socialLinks.github;
    portfolioController.text = profile.socialLinks.portfolio;

    currentRole.value = profile.currentRole;
    profileImagePath.value = profile.profileImagePath;
    bannerImagePath.value = profile.bannerImagePath;
    resumePath.value = profile.resumePath;
    isVerified.value = profile.isVerified;
    immediateJoiner.value = profile.jobPreference.immediateJoiner;

    skills.assignAll(profile.skills);
    educationEntries.assignAll(profile.education);
    experienceEntries.assignAll(profile.experience);
    certificationEntries.assignAll(profile.certifications);
    preferredLocations.assignAll(profile.jobPreference.preferredLocations);
    preferredCategories.assignAll(profile.jobPreference.preferredCategories);
  }

  void _bindFormListeners() {
    final List<TextEditingController> controllers = <TextEditingController>[
      fullNameController,
      emailController,
      phoneController,
      genderController,
      dobController,
      currentAddressController,
      preferredLocationController,
      aboutMeController,
      currentJobTitleController,
      companyNameController,
      totalExperienceController,
      currentSalaryController,
      expectedSalaryController,
      noticePeriodController,
      preferredShiftController,
      workTypeController,
      preferredCategoryController,
      linkedInController,
      githubController,
      portfolioController,
    ];
    for (final TextEditingController controller in controllers) {
      controller.addListener(_markChanged);
    }
  }

  void _markChanged() {
    if (!_bootstrapped) {
      return;
    }
    hasUnsavedChanges.value = true;
    _changeTick.value += 1;
    _recomputeCompletion();
  }

  void _recomputeCompletion() {
    final int score = _calculateDetailedProfileCompletion();
    profileCompletion.value = score;
    _jobSeekerController.profileStrength.value = score;
  }

  int _calculateDetailedProfileCompletion() {
    bool filled(String value) => value.trim().isNotEmpty;

    int score = 0;

    if (filled(fullNameController.text)) score += 5;
    if (filled(emailController.text)) score += 4;
    if (filled(phoneController.text)) score += 4;
    if (filled(genderController.text)) score += 3;
    if (filled(dobController.text)) score += 4;
    if (filled(currentAddressController.text)) score += 4;
    if (filled(preferredLocationController.text)) score += 4;
    if (filled(aboutMeController.text)) score += 6;
    if (filled(profileImagePath.value)) score += 6;
    if (filled(bannerImagePath.value)) score += 4;

    if (filled(currentJobTitleController.text)) score += 4;
    if (filled(companyNameController.text)) score += 4;
    if (filled(totalExperienceController.text)) score += 4;
    if (filled(currentSalaryController.text)) score += 2;
    if (filled(expectedSalaryController.text)) score += 2;
    if (filled(noticePeriodController.text)) score += 2;
    if (filled(preferredShiftController.text)) score += 2;
    if (filled(workTypeController.text)) score += 2;
    if (filled(preferredCategoryController.text)) score += 2;

    if (filled(resumePath.value)) score += 8;
    if (filled(linkedInController.text)) score += 4;
    if (filled(githubController.text)) score += 2;
    if (filled(portfolioController.text)) score += 2;

    if (skills.isNotEmpty) score += 4;
    if (skills.length >= 5) score += 2;
    if (educationEntries.isNotEmpty) score += 4;
    if (educationEntries.length >= 2) score += 2;
    if (experienceEntries.isNotEmpty) score += 4;
    if (certificationEntries.isNotEmpty) score += 2;
    if (preferredLocations.isNotEmpty) score += 1;
    if (preferredCategories.isNotEmpty) score += 1;

    return score.clamp(0, 100);
  }

  JobSeekerProfileDetailModel _buildModel() {
    return JobSeekerProfileDetailModel(
      uid: phoneController.text.trim().isEmpty
          ? 'local-user'
          : 'uid-${phoneController.text.trim()}',
      name: fullNameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      gender: genderController.text.trim(),
      dob: dobController.text.trim(),
      currentRole: currentRole.value,
      skills: skills.toList(),
      education: educationEntries.toList(),
      experience: experienceEntries.toList(),
      certifications: certificationEntries.toList(),
      resumePath: resumePath.value,
      profileImagePath: profileImagePath.value,
      bannerImagePath: bannerImagePath.value,
      preferredJobCategory: preferredCategoryController.text.trim(),
      location: preferredLocationController.text.trim(),
      currentAddress: currentAddressController.text.trim(),
      aboutMe: aboutMeController.text.trim(),
      currentJobTitle: currentJobTitleController.text.trim(),
      companyName: companyNameController.text.trim(),
      totalExperience: totalExperienceController.text.trim(),
      currentSalary: currentSalaryController.text.trim(),
      expectedSalary: expectedSalaryController.text.trim(),
      noticePeriod: noticePeriodController.text.trim(),
      preferredShift: preferredShiftController.text.trim(),
      workType: workTypeController.text.trim(),
      isVerified: isVerified.value,
      socialLinks: SocialLinks(
        linkedIn: linkedInController.text.trim(),
        github: githubController.text.trim(),
        portfolio: portfolioController.text.trim(),
        website: '',
        instagram: '',
        twitter: '',
      ),
      jobPreference: JobPreference(
        expectedSalary: expectedSalaryController.text.trim(),
        preferredLocations: preferredLocations.toList(),
        preferredCategories: preferredCategories.toList(),
        preferredJobType: workTypeController.text.trim(),
        immediateJoiner: immediateJoiner.value,
        preferredShift: preferredShiftController.text.trim(),
        workType: workTypeController.text.trim(),
      ),
    );
  }

  Future<void> _autoSaveDraft() async {
    if (!hasUnsavedChanges.value || !_bootstrapped) {
      return;
    }
    await _repository.saveDraft(_buildModel());
  }

  Future<void> saveProfile() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }
    isSaving.value = true;
    final JobSeekerProfileDetailModel model = _buildModel();
    await _repository.upsertProfile(model);
    await _repository.syncToRemote(model);
    _jobSeekerController.nameController.text = fullNameController.text.trim();
    _jobSeekerController.locationController.text = preferredLocationController
        .text
        .trim();
    _jobSeekerController.dobController.text = dobController.text.trim();
    _jobSeekerController.profileImagePath.value = profileImagePath.value;
    _jobSeekerController.resumePath.value = resumePath.value;
    _jobSeekerController.selectedSkills.assignAll(skills);
    _jobSeekerController.isFresher.value = experienceEntries.isEmpty;

    if (educationEntries.isNotEmpty) {
      final EducationEntry education = educationEntries.first;
      _jobSeekerController.highestQualificationController.text =
          education.degree;
      _jobSeekerController.degreeController.text = education.degree;
      _jobSeekerController.fieldOfStudyController.text = education.university;
      _jobSeekerController.collegeController.text = education.college;
      _jobSeekerController.yearOfPassingController.text = education.endYear;
    }

    if (experienceEntries.isNotEmpty) {
      final ExperienceEntry experience = experienceEntries.first;
      _jobSeekerController.companyController.text = experience.company;
      _jobSeekerController.roleController.text = experience.role;
      _jobSeekerController.yearsController.text = experience.duration;
    } else {
      _jobSeekerController.companyController.clear();
      _jobSeekerController.roleController.clear();
      _jobSeekerController.yearsController.clear();
    }

    _jobSeekerController.profileStrength.value = profileCompletion.value;
    await _jobSeekerController.saveProfile();
    hasUnsavedChanges.value = false;
    isSaving.value = false;
    Get.back<void>();
    Get.snackbar('Saved', 'Profile updated successfully');
  }

  Future<bool> onBackRequested() async {
    if (!hasUnsavedChanges.value) {
      return true;
    }
    final bool? shouldLeave = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Unsaved Changes'),
        content: const Text(
          'You have unsaved changes. Do you want to leave this page?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('Leave'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    return shouldLeave ?? false;
  }

  Future<void> pickProfileImage({required bool useCamera}) async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: useCamera ? ImageSource.camera : ImageSource.gallery,
    );
    if (file == null) {
      return;
    }
    profileImagePath.value = await _repository.uploadProfileImage(file.path);
    _markChanged();
  }

  Future<void> pickBannerImage({required bool useCamera}) async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: useCamera ? ImageSource.camera : ImageSource.gallery,
    );
    if (file == null) {
      return;
    }
    bannerImagePath.value = await _repository.uploadProfileImage(file.path);
    _markChanged();
  }

  Future<void> pickResumeFile() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['pdf'],
    );
    if (result == null || result.files.single.path == null) {
      return;
    }
    resumePath.value = await _repository.uploadResume(
      result.files.single.path!,
    );
    _markChanged();
  }

  Future<void> viewResume() async {
    await _jobSeekerController.openResumeDocument(resumePath.value);
  }

  Future<void> addCertificationFile({
    required String certificateName,
    required String organization,
  }) async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['pdf', 'png', 'jpg', 'jpeg'],
    );
    if (result == null || result.files.single.path == null) {
      return;
    }
    certificationEntries.add(
      CertificationEntry(
        name: certificateName,
        organization: organization,
        filePath: result.files.single.path!,
      ),
    );
    _markChanged();
  }

  void addSkill(String value) {
    final String skill = value.trim();
    if (skill.isEmpty || skills.contains(skill)) {
      return;
    }
    if (skills.length >= 30) {
      Get.snackbar('Limit', 'Maximum 30 skills allowed');
      return;
    }
    skills.add(skill);
    skillSearchController.clear();
    _markChanged();
  }

  void removeSkill(String value) {
    skills.remove(value);
    _markChanged();
  }

  void addEducation(EducationEntry entry) {
    educationEntries.add(entry);
    _markChanged();
  }

  void removeEducation(int index) {
    educationEntries.removeAt(index);
    _markChanged();
  }

  void addExperience(ExperienceEntry entry) {
    experienceEntries.add(entry);
    _markChanged();
  }

  void removeExperience(int index) {
    experienceEntries.removeAt(index);
    _markChanged();
  }

  void removeCertification(int index) {
    certificationEntries.removeAt(index);
    _markChanged();
  }

  void addPreferredLocation(String value) {
    final String normalized = value.trim();
    if (normalized.isEmpty || preferredLocations.contains(normalized)) {
      return;
    }
    preferredLocations.add(normalized);
    _markChanged();
  }

  void removePreferredLocation(String value) {
    preferredLocations.remove(value);
    _markChanged();
  }

  void addPreferredCategory(String value) {
    final String normalized = value.trim();
    if (normalized.isEmpty || preferredCategories.contains(normalized)) {
      return;
    }
    preferredCategories.add(normalized);
    _markChanged();
  }

  void removePreferredCategory(String value) {
    preferredCategories.remove(value);
    _markChanged();
  }

  void updateImmediateJoiner(bool value) {
    immediateJoiner.value = value;
    _markChanged();
  }

  Iterable<String> filteredSkillSuggestions(String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return skillSuggestions.where((String item) => !skills.contains(item));
    }
    return skillSuggestions.where(
      (String item) =>
          item.toLowerCase().contains(normalized) && !skills.contains(item),
    );
  }

  @override
  void onClose() {
    _autosaveWorker?.dispose();
    final List<TextEditingController> controllers = <TextEditingController>[
      fullNameController,
      emailController,
      phoneController,
      genderController,
      dobController,
      currentAddressController,
      preferredLocationController,
      aboutMeController,
      currentJobTitleController,
      companyNameController,
      totalExperienceController,
      currentSalaryController,
      expectedSalaryController,
      noticePeriodController,
      preferredShiftController,
      workTypeController,
      preferredCategoryController,
      skillSearchController,
      linkedInController,
      githubController,
      portfolioController,
    ];
    for (final TextEditingController controller in controllers) {
      controller.dispose();
    }
    super.onClose();
  }
}
