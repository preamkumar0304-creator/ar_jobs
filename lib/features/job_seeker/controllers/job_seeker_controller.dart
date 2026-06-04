import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/models/application_model.dart';
import '../../../data/models/job_model.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/services/dummy_data_service.dart';
import '../../../data/services/local_storage_service.dart';
import '../models/education_profile_entry_model.dart';
import '../../subscription/controllers/subscription_controller.dart';

class JobSeekerController extends GetxController {
  final LocalStorageService _storage = LocalStorageService.instance;
  final SubscriptionController _subscriptionController =
      Get.find<SubscriptionController>();

  final RxList<JobModel> jobs = <JobModel>[].obs;
  final RxList<ApplicationModel> applications = <ApplicationModel>[].obs;
  final RxList<String> notifications = <String>[].obs;
  final RxList<Map<String, String>> messages = <Map<String, String>>[].obs;

  final RxString searchQuery = ''.obs;
  final RxString selectedLocationFilter = 'Any'.obs;
  final RxString selectedJobTypeFilter = 'Any'.obs;
  final RxString selectedSalaryFilter = 'Any'.obs;
  final RxString selectedExperienceFilter = 'Any'.obs;
  final RxString selectedWorkModeFilter = 'Any'.obs;
  final RxString selectedIndustryFilter = 'Any'.obs;
  final RxString selectedCompanyFilter = 'Any'.obs;
  final RxString selectedDatePostedFilter = 'Any'.obs;
  final RxBool remoteOnlyFilter = false.obs;
  final RxBool nearbyJobsFilter = false.obs;
  final Rx<RangeValues> salaryRangeFilter = const RangeValues(0, 200000).obs;
  final RxList<String> selectedSkillFilters = <String>[].obs;
  final RxList<String> recentSearches = <String>[].obs;
  final RxSet<String> bookmarkedJobIds = <String>{}.obs;

  final GlobalKey<FormState> basicInfoFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> educationFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> experienceFormKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController collegeController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController roleController = TextEditingController();
  final TextEditingController yearsController = TextEditingController();
  final TextEditingController currentCtcController = TextEditingController();
  final TextEditingController experienceNotesController =
      TextEditingController();

  final TextEditingController highestQualificationController =
      TextEditingController();
  final TextEditingController degreeController = TextEditingController();
  final TextEditingController fieldOfStudyController = TextEditingController();
  final TextEditingController yearOfPassingController = TextEditingController();
  final TextEditingController educationTypeController = TextEditingController(
    text: EducationType.sslc.label,
  );
  final TextEditingController skillSearchController = TextEditingController();
  final TextEditingController otherSkillController = TextEditingController();

  final FocusNode locationFocusNode = FocusNode();
  final FocusNode highestQualificationFocusNode = FocusNode();
  final FocusNode degreeFocusNode = FocusNode();
  final FocusNode fieldFocusNode = FocusNode();
  final FocusNode yearFocusNode = FocusNode();

  final RxList<String> selectedSkills = <String>[].obs;
  final List<String> availableSkills = <String>[
    'Flutter',
    'Dart',
    'Firebase',
    'REST API',
    'Android',
    'iOS',
    'SQL',
    'Git',
  ];
  final RxList<EducationProfileEntry> educationEntries =
      <EducationProfileEntry>[].obs;
  final Rx<EducationType> selectedEducationType = EducationType.sslc.obs;
  final RxInt editingEducationIndex = (-1).obs;
  final RxString selectedPreferredJobType = ''.obs;
  final RxBool isSavingProfile = false.obs;
  final RxString skillSearchQuery = ''.obs;
  final RxInt educationDraftVersion = 0.obs;
  final Map<String, TextEditingController> educationFieldControllers =
      <String, TextEditingController>{};

  final List<String> locationOptions = <String>[
    'Coimbatore, Tamil Nadu',
    'Chennai, Tamil Nadu',
    'Bengaluru, Karnataka',
    'Hyderabad, Telangana',
    'Pune, Maharashtra',
    'Noida, Uttar Pradesh',
    'Delhi, NCR',
    'Kochi, Kerala',
    'Remote',
  ];

  final List<String> highestQualificationOptions = <String>[
    '10th Pass',
    '12th Pass',
    'Diploma',
    "Bachelor's Degree",
    "Master's Degree",
    'PhD',
  ];

  final Map<String, List<String>> degreeOptionsByQualification =
      <String, List<String>>{
        '10th Pass': <String>['General'],
        '12th Pass': <String>['Science', 'Commerce', 'Arts'],
        'Diploma': <String>[
          'Diploma in Computer Science',
          'Diploma in Mechanical',
          'Diploma in Civil',
          'Diploma in Electronics',
        ],
        "Bachelor's Degree": <String>['B.E / B.Tech', 'B.Sc', 'B.Com', 'BA'],
        "Master's Degree": <String>['MBA', 'MCA', 'M.Tech'],
        'PhD': <String>['PhD'],
      };

  final List<String> fieldOfStudyOptions = <String>[
    'Computer Science',
    'Mechanical',
    'Civil',
    'Electronics',
    'Commerce',
    'Arts',
  ];

  final List<String> salaryFilterOptions = <String>[
    'Any',
    'Up to 30k',
    '30k - 50k',
    '50k+',
  ];

  final List<String> experienceFilterOptions = <String>[
    'Any',
    'Fresher',
    '1 Year',
    '2 Years',
    '3+ Years',
    '5+ Years',
  ];

  final List<String> workModeFilterOptions = <String>[
    'Any',
    'Remote',
    'Hybrid',
    'Onsite',
  ];

  final List<String> industryFilterOptions = <String>[
    'Any',
    'IT',
    'Software',
    'Marketing',
    'Sales',
    'HR',
    'Finance',
    'Healthcare',
    'Engineering',
    'BPO',
  ];

  final List<String> companyFilterOptions = <String>[
    'Any',
    'Startup',
    'MNC',
    'Product Based',
    'Service Based',
  ];

  final List<String> datePostedFilterOptions = <String>[
    'Any',
    'Last 24 hours',
    'Last 3 days',
    'Last 7 days',
    'Last 30 days',
  ];

  final RxString profileImagePath = ''.obs;
  final RxString resumePath = ''.obs;
  final RxString experienceCertificatePath = ''.obs;
  final RxBool isFresher = true.obs;
  final RxInt setupStep = 0.obs;
  final RxInt profileStrength = 0.obs;
  final RxString greetingName = 'Arun'.obs;
  final RxString profileDisplayName = 'Job Seeker'.obs;
  final RxString preferredLanguage = 'English'.obs;

  final Map<String, int> _postedDaysByJobId = <String, int>{
    '1': 1,
    '2': 3,
    '3': 7,
    '4': 14,
  };

  final Map<String, String> _companyTypeByName = <String, String>{
    'TechNova Solutions': 'Service Based',
    'OctaSoft Technologies': 'Startup',
    'Brainybeam IT': 'Product Based',
    'Pixel Studio': 'MNC',
  };

  final Map<String, List<String>> _ugDepartmentsByDegree = <String, List<String>>{
    'B.E': <String>[
      'Computer Science and Engineering',
      'Mechanical Engineering',
      'Civil Engineering',
      'Electronics and Communication',
      'Electrical and Electronics',
      'Information Technology',
    ],
    'B.Tech': <String>[
      'Computer Science and Engineering',
      'Artificial Intelligence and Data Science',
      'Information Technology',
      'Biotechnology',
      'Chemical Engineering',
      'Robotics',
    ],
    'B.Sc': <String>[
      'Computer Science',
      'Mathematics',
      'Physics',
      'Chemistry',
      'Biotechnology',
      'Statistics',
    ],
    'B.Com': <String>[
      'Accounting and Finance',
      'Banking and Insurance',
      'Corporate Secretaryship',
      'Taxation',
      'General Commerce',
    ],
    'BBA': <String>[
      'Marketing',
      'Human Resources',
      'Finance',
      'Business Analytics',
      'Operations',
    ],
    'BA': <String>[
      'English',
      'Economics',
      'History',
      'Political Science',
      'Sociology',
      'Journalism',
    ],
    'BCA': <String>[
      'Software Development',
      'Cloud Computing',
      'Cyber Security',
      'Data Analytics',
      'Mobile Application Development',
    ],
    'Other': <String>['General'],
  };

  final Map<String, List<String>> _pgDepartmentsByDegree = <String, List<String>>{
    'M.E': <String>[
      'Structural Engineering',
      'Power Systems',
      'Embedded Systems',
      'Computer Science Engineering',
      'Manufacturing Engineering',
    ],
    'M.Tech': <String>[
      'Data Science',
      'Artificial Intelligence',
      'Cyber Security',
      'VLSI Design',
      'Cloud Computing',
      'Software Engineering',
    ],
    'MBA': <String>[
      'Marketing',
      'Finance',
      'Human Resources',
      'Operations',
      'Business Analytics',
    ],
    'MCA': <String>[
      'Application Development',
      'Cloud and DevOps',
      'Data Engineering',
      'AI and ML',
      'Cyber Security',
    ],
    'M.Sc': <String>[
      'Computer Science',
      'Mathematics',
      'Physics',
      'Biotechnology',
      'Data Science',
    ],
    'MA': <String>[
      'English',
      'Economics',
      'Public Administration',
      'Sociology',
      'Journalism',
    ],
    'M.Com': <String>[
      'Accounting',
      'Finance',
      'Banking',
      'Taxation',
      'Corporate Accounting',
    ],
    'Other': <String>['General'],
  };

  List<String> get yearOfPassingOptions {
    final int current = DateTime.now().year;
    return <String>[
      for (int year = current; year >= 1980; year--) '$year',
    ];
  }

  List<String> get experienceYearOptions => <String>[
    for (int year = 1; year <= 10; year++) '$year Year${year > 1 ? 's' : ''}',
    '10+ Years',
  ];

  List<String> get supportedEducationTypes => EducationType.values
      .map((EducationType item) => item.label)
      .toList();

  List<EducationFieldDefinition> get activeEducationFields =>
      EducationCatalog.fieldMap[selectedEducationType.value] ??
      <EducationFieldDefinition>[];

  List<String> get departmentOptionsForSelectedDegree {
    final String degreeType = educationControllerFor('degreeType').text.trim();
    if (selectedEducationType.value == EducationType.ugDegree) {
      return _ugDepartmentsByDegree[degreeType] ?? <String>['General'];
    }
    if (selectedEducationType.value == EducationType.pgDegree) {
      return _pgDepartmentsByDegree[degreeType] ?? <String>['General'];
    }
    return <String>[];
  }

  List<String> get suggestedSkillsForProfile {
    final List<String> recommended = SkillCatalog.skillsForEntries(
      educationEntries.toList(),
    );
    if (recommended.isNotEmpty) {
      return recommended;
    }
    return <String>[
      'Flutter',
      'Dart',
      'Firebase',
      'REST API',
      'Android',
      'SQL',
      'Git',
    ];
  }

  List<String> get filteredSkillSuggestions {
    final String query = skillSearchQuery.value.trim().toLowerCase();
    return suggestedSkillsForProfile.where((String skill) {
      final bool hasQuery = query.isEmpty || skill.toLowerCase().contains(query);
      final bool alreadySelected = selectedSkills.any(
        (String item) => item.toLowerCase() == skill.toLowerCase(),
      );
      return hasQuery && !alreadySelected;
    }).toList();
  }

  List<String> get recommendedJobRoles => SkillCatalog.recommendedRoles(
    entries: educationEntries.toList(),
    selectedSkills: selectedSkills.toList(),
  );

  List<String> get jobTypeFilterOptions {
    final Set<String> types = jobs.map((JobModel e) => e.jobType).toSet();
    return <String>['Any', ...types];
  }

  List<String> get locationFilterOptions {
    final Set<String> locations = jobs.map((JobModel e) => e.location).toSet();
    return <String>['Any', ...locations];
  }

  List<String> get degreeOptions {
    return degreeOptionsByQualification[highestQualificationController.text] ??
        <String>[];
  }

  Iterable<String> locationSuggestions(String query) =>
      _rankedSuggestions(locationOptions, query);

  Iterable<String> highestQualificationSuggestions(String query) =>
      _rankedSuggestions(highestQualificationOptions, query);

  Iterable<String> degreeSuggestions(String query) =>
      _rankedSuggestions(degreeOptions, query);

  Iterable<String> fieldSuggestions(String query) =>
      _rankedSuggestions(fieldOfStudyOptions, query);

  Iterable<String> yearSuggestions(String query) =>
      _rankedSuggestions(yearOfPassingOptions, query);

  Iterable<String> _rankedSuggestions(List<String> source, String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return source.take(8);
    }
    final List<String> starts = source
        .where((String e) => e.toLowerCase().startsWith(normalized))
        .toList();
    final List<String> contains = source
        .where(
          (String e) =>
              e.toLowerCase().contains(normalized) &&
              !e.toLowerCase().startsWith(normalized),
        )
        .toList();
    return <String>[...starts, ...contains];
  }

  void initializeEducationDraft() {
    final Set<String> keys = EducationCatalog.fieldMap.values
        .expand((List<EducationFieldDefinition> fields) => fields)
        .map((EducationFieldDefinition field) => field.key)
        .toSet();
    for (final String key in keys) {
      educationFieldControllers.putIfAbsent(key, TextEditingController.new);
    }
  }

  TextEditingController educationControllerFor(String key) {
    return educationFieldControllers.putIfAbsent(
      key,
      TextEditingController.new,
    );
  }

  void setEducationTypeByLabel(String label) {
    final EducationType nextType = EducationTypeX.fromLabel(label);
    if (selectedEducationType.value == nextType) return;
    selectedEducationType.value = nextType;
    educationTypeController.text = nextType.label;
    editingEducationIndex.value = -1;
    _clearEducationDraftFields();
    selectedPreferredJobType.value = '';
    _recalculateProfileStrength();
  }

  void setEducationFieldValue(String key, String value) {
    final TextEditingController controller = educationControllerFor(key);
    if (controller.text != value) {
      controller.text = value;
      controller.selection = TextSelection.collapsed(offset: value.length);
    }
    if (key == 'degreeType' &&
        (selectedEducationType.value == EducationType.ugDegree ||
            selectedEducationType.value == EducationType.pgDegree)) {
      final TextEditingController majorController = educationControllerFor('major');
      final List<String> departments = departmentOptionsForSelectedDegree;
      if (departments.isNotEmpty && !departments.contains(majorController.text)) {
        majorController.clear();
      }
    }
    if (key == 'degreeType' ||
        key == 'major' ||
        key == 'diplomaCourse' ||
        key == 'tradeName') {
      selectedSkills.removeWhere(
        (String skill) => !suggestedSkillsForProfile.contains(skill),
      );
    }
    if (key == 'degreeType') {
      educationDraftVersion.value++;
    }
    _recalculateProfileStrength();
  }

  bool addOrUpdateEducationEntry() {
    if (!(educationFormKey.currentState?.validate() ?? false)) {
      return false;
    }
    if (selectedEducationType.value == EducationType.sslc &&
        selectedPreferredJobType.value.trim().isEmpty) {
      return false;
    }

    final Map<String, String> data = <String, String>{};
    for (final EducationFieldDefinition field in activeEducationFields) {
      final String value = educationControllerFor(field.key).text.trim();
      if (value.isNotEmpty) {
        data[field.key] = value;
      }
    }

    final EducationProfileEntry entry = EducationProfileEntry(
      id: editingEducationIndex.value >= 0
          ? educationEntries[editingEducationIndex.value].id
          : DateTime.now().microsecondsSinceEpoch.toString(),
      type: selectedEducationType.value,
      fields: data,
      skills: selectedSkills.toList(),
      preferredJobType: selectedPreferredJobType.value,
    );

    if (editingEducationIndex.value >= 0) {
      educationEntries[editingEducationIndex.value] = entry;
      editingEducationIndex.value = -1;
    } else {
      educationEntries.add(entry);
    }
    _syncLegacyEducationFields();
    _clearEducationDraftFields();
    selectedPreferredJobType.value = '';
    _recalculateProfileStrength();
    return true;
  }

  void editEducationEntry(int index) {
    if (index < 0 || index >= educationEntries.length) {
      return;
    }
    final EducationProfileEntry entry = educationEntries[index];
    selectedEducationType.value = entry.type;
    educationTypeController.text = entry.type.label;
    editingEducationIndex.value = index;
    _clearEducationDraftFields();
    for (final MapEntry<String, String> item in entry.fields.entries) {
      educationControllerFor(item.key).text = item.value;
    }
    selectedPreferredJobType.value = entry.preferredJobType;
    educationDraftVersion.value++;
  }

  void removeEducationEntry(int index) {
    if (index < 0 || index >= educationEntries.length) {
      return;
    }
    educationEntries.removeAt(index);
    if (editingEducationIndex.value == index) {
      editingEducationIndex.value = -1;
      _clearEducationDraftFields();
    } else if (editingEducationIndex.value > index) {
      editingEducationIndex.value -= 1;
    }
    _syncLegacyEducationFields();
    selectedSkills.removeWhere(
      (String skill) => !suggestedSkillsForProfile.contains(skill),
    );
    _recalculateProfileStrength();
  }

  String? validateEducationField(
    EducationFieldDefinition field,
    String? value,
  ) {
    if (!field.required) {
      return null;
    }
    final String normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return '${field.label} is required';
    }
    if (field.inputType == EducationFieldInputType.numeric &&
        !RegExp(r'^[0-9]+(\.[0-9]{1,2})?$').hasMatch(normalized)) {
      return 'Enter valid numbers only';
    }
    if (field.inputType == EducationFieldInputType.year &&
        !yearOfPassingOptions.contains(normalized)) {
      return 'Select a valid year';
    }
    if (field.key == 'major' &&
        (selectedEducationType.value == EducationType.ugDegree ||
            selectedEducationType.value == EducationType.pgDegree)) {
      final List<String> departments = departmentOptionsForSelectedDegree;
      if (departments.isNotEmpty && !departments.contains(normalized)) {
        return 'Select a valid department';
      }
    }
    return null;
  }

  void setPreferredJobType(String value) {
    selectedPreferredJobType.value = value;
  }

  Future<void> pickDobDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    DateTime initial = DateTime(now.year - 20, 1, 1);
    final String existing = dobController.text.trim();
    if (existing.isNotEmpty) {
      try {
        initial = DateFormat('dd/MM/yyyy').parseStrict(existing);
      } catch (_) {}
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: now,
      helpText: 'Select Date of Birth',
    );
    if (picked == null) {
      return;
    }
    dobController.text = DateFormat('dd/MM/yyyy').format(picked);
  }

  void addSkillFromInput() {
    final String value = skillSearchController.text.trim();
    if (value.isEmpty) {
      return;
    }
    toggleSkill(value);
    skillSearchController.clear();
  }

  void addOtherSkill() {
    final String value = otherSkillController.text.trim();
    if (value.isEmpty) {
      return;
    }
    toggleSkill(value);
    otherSkillController.clear();
  }

  bool get shouldShowPreferredJobType => educationEntries.any(
    (EducationProfileEntry entry) => entry.type == EducationType.sslc,
  );

  bool get hasEducationEntries => educationEntries.isNotEmpty;

  void _clearEducationDraftFields() {
    for (final TextEditingController controller in educationFieldControllers.values) {
      controller.clear();
    }
    educationDraftVersion.value++;
  }

  void _syncLegacyEducationFields() {
    if (educationEntries.isEmpty) {
      highestQualificationController.clear();
      degreeController.clear();
      fieldOfStudyController.clear();
      collegeController.clear();
      yearOfPassingController.clear();
      return;
    }
    final EducationProfileEntry latest = educationEntries.last;
    highestQualificationController.text = latest.type.label;
    degreeController.text = latest.fields['degreeType'] ?? latest.type.label;
    fieldOfStudyController.text =
        latest.fields['major'] ??
        latest.fields['stream'] ??
        latest.fields['specialization'] ??
        latest.fields['researchArea'] ??
        '';
    collegeController.text =
        latest.fields['collegeName'] ??
        latest.fields['schoolName'] ??
        latest.fields['instituteName'] ??
        latest.fields['universityName'] ??
        '';
    yearOfPassingController.text = latest.fields['passedOutYear'] ?? '';
  }

  List<JobModel> get filteredJobs {
    final String query = searchQuery.value.trim().toLowerCase();
    return jobs.where((JobModel job) {
      final bool queryMatch =
          query.isEmpty ||
          job.title.toLowerCase().contains(query) ||
          job.company.toLowerCase().contains(query) ||
          job.location.toLowerCase().contains(query) ||
          job.skills.any((String skill) => skill.toLowerCase().contains(query));
      final bool locationMatch =
          selectedLocationFilter.value == 'Any' ||
          job.location == selectedLocationFilter.value;
      final bool typeMatch =
          selectedJobTypeFilter.value == 'Any' ||
          job.jobType == selectedJobTypeFilter.value;
      final bool salaryBandMatch = _matchesSalaryFilter(job.salaryRange);
      final bool salaryRangeMatch = _matchesSalaryRange(job.salaryRange);
      final bool experienceMatch = _matchesExperienceFilter(job);
      final bool workModeMatch = _matchesWorkModeFilter(job);
      final bool industryMatch = _matchesIndustryFilter(job);
      final bool companyTypeMatch = _matchesCompanyFilter(job);
      final bool datePostedMatch = _matchesDatePostedFilter(job);
      final bool skillFilterMatch = _matchesSkillFilters(job);
      final bool remoteOnlyMatch = !remoteOnlyFilter.value || _isRemoteJob(job);
      final bool nearbyMatch = !nearbyJobsFilter.value || _isNearbyJob(job);
      return queryMatch &&
          locationMatch &&
          typeMatch &&
          salaryBandMatch &&
          salaryRangeMatch &&
          experienceMatch &&
          workModeMatch &&
          industryMatch &&
          companyTypeMatch &&
          datePostedMatch &&
          skillFilterMatch &&
          remoteOnlyMatch &&
          nearbyMatch;
    }).toList();
  }

  bool _matchesSalaryFilter(String salaryRange) {
    final String filter = selectedSalaryFilter.value;
    if (filter == 'Any') {
      return true;
    }
    final int maxSalary = _extractMaxSalary(salaryRange);
    if (filter == 'Up to 30k') {
      return maxSalary <= 30000;
    }
    if (filter == '30k - 50k') {
      return maxSalary > 30000 && maxSalary <= 50000;
    }
    return maxSalary > 50000;
  }

  bool _matchesSalaryRange(String salaryRange) {
    final int maxSalary = _extractMaxSalary(salaryRange);
    if (maxSalary == 0) {
      return true;
    }
    return maxSalary >= salaryRangeFilter.value.start &&
        maxSalary <= salaryRangeFilter.value.end;
  }

  bool _matchesExperienceFilter(JobModel job) {
    final String filter = selectedExperienceFilter.value;
    if (filter == 'Any') {
      return true;
    }
    final String value = job.experienceRequired.toLowerCase();
    if (filter == 'Fresher') {
      return value.isEmpty || value.contains('0') || value.contains('fresher');
    }
    if (filter == '1 Year') {
      return value.contains('1');
    }
    if (filter == '2 Years') {
      return value.contains('2');
    }
    if (filter == '3+ Years') {
      return value.contains('3') || value.contains('4') || value.contains('5');
    }
    return value.contains('5') || value.contains('6') || value.contains('7');
  }

  bool _matchesWorkModeFilter(JobModel job) {
    final String filter = selectedWorkModeFilter.value;
    if (filter == 'Any') {
      return true;
    }
    if (filter == 'Remote') {
      return _isRemoteJob(job);
    }
    if (filter == 'Hybrid') {
      return job.jobType.toLowerCase().contains('hybrid');
    }
    return job.jobType.toLowerCase().contains('on-site') ||
        job.jobType.toLowerCase().contains('onsite') ||
        job.jobType.toLowerCase().contains('office');
  }

  bool _matchesIndustryFilter(JobModel job) {
    if (selectedIndustryFilter.value == 'Any') {
      return true;
    }
    final String filter = selectedIndustryFilter.value.toLowerCase();
    final String content = '${job.title} ${job.description} ${job.roleCategory}'
        .toLowerCase();
    return content.contains(filter);
  }

  bool _matchesCompanyFilter(JobModel job) {
    if (selectedCompanyFilter.value == 'Any') {
      return true;
    }
    final String type = _companyTypeByName[job.company] ?? '';
    return type == selectedCompanyFilter.value;
  }

  bool _matchesDatePostedFilter(JobModel job) {
    if (selectedDatePostedFilter.value == 'Any') {
      return true;
    }
    final int postedDays = _postedDaysByJobId[job.id] ?? 30;
    if (selectedDatePostedFilter.value == 'Last 24 hours') {
      return postedDays <= 1;
    }
    if (selectedDatePostedFilter.value == 'Last 3 days') {
      return postedDays <= 3;
    }
    if (selectedDatePostedFilter.value == 'Last 7 days') {
      return postedDays <= 7;
    }
    return postedDays <= 30;
  }

  bool _matchesSkillFilters(JobModel job) {
    if (selectedSkillFilters.isEmpty) {
      return true;
    }
    final Set<String> jobSkills = job.skills
        .map((String item) => item.toLowerCase())
        .toSet();
    return selectedSkillFilters.any(
      (String item) => jobSkills.contains(item.toLowerCase()),
    );
  }

  bool _isRemoteJob(JobModel job) {
    final String type = job.jobType.toLowerCase();
    return type.contains('remote') || job.location.toLowerCase() == 'remote';
  }

  bool _isNearbyJob(JobModel job) {
    final String userLocation = locationController.text.trim().toLowerCase();
    if (userLocation.isEmpty) {
      return true;
    }
    final String cityToken = userLocation.split(',').first.trim();
    return job.location.toLowerCase().contains(cityToken);
  }

  int _extractMaxSalary(String value) {
    final Iterable<Match> matches = RegExp(r'\d[\d,]*').allMatches(value);
    if (matches.isEmpty) {
      return 0;
    }
    final List<int> values = matches
        .map((Match m) => int.tryParse(m.group(0)!.replaceAll(',', '')) ?? 0)
        .toList();
    values.sort();
    return values.isEmpty ? 0 : values.last;
  }

  Future<void> initialize() async {
    jobs.assignAll(DummyDataService.jobs());
    notifications.assignAll(DummyDataService.notifications());
    messages.assignAll(DummyDataService.messages());
    final List<ApplicationModel> storedApplications = _storage
        .getApplications();
    applications.assignAll(
      storedApplications.isEmpty
          ? DummyDataService.applications()
          : storedApplications,
    );
    initializeEducationDraft();
    _restoreProfile();
    _restoreFilterPreferences();
    _bindListeners();
    _recalculateProfileStrength();
    _updateGreetingName();
  }

  void _restoreFilterPreferences() {
    final Map<String, dynamic>? prefs = _storage.getJobFilterPreferences();
    if (prefs == null) {
      return;
    }
    selectedLocationFilter.value = prefs['location'] as String? ?? 'Any';
    selectedJobTypeFilter.value = prefs['jobType'] as String? ?? 'Any';
    selectedSalaryFilter.value = prefs['salaryBand'] as String? ?? 'Any';
    selectedExperienceFilter.value = prefs['experience'] as String? ?? 'Any';
    selectedWorkModeFilter.value = prefs['workMode'] as String? ?? 'Any';
    selectedIndustryFilter.value = prefs['industry'] as String? ?? 'Any';
    selectedCompanyFilter.value = prefs['company'] as String? ?? 'Any';
    selectedDatePostedFilter.value = prefs['datePosted'] as String? ?? 'Any';
    remoteOnlyFilter.value = prefs['remoteOnly'] as bool? ?? false;
    nearbyJobsFilter.value = prefs['nearbyOnly'] as bool? ?? false;
    final double start = (prefs['salaryStart'] as num?)?.toDouble() ?? 0;
    final double end = (prefs['salaryEnd'] as num?)?.toDouble() ?? 200000;
    salaryRangeFilter.value = RangeValues(start, end);
    selectedSkillFilters.assignAll(
      List<String>.from(prefs['skills'] as List<dynamic>? ?? <dynamic>[]),
    );
    recentSearches.assignAll(
      List<String>.from(
        prefs['recentSearches'] as List<dynamic>? ?? <dynamic>[],
      ),
    );
  }

  Future<void> saveFilterPreferences() async {
    await _storage.setJobFilterPreferences(<String, dynamic>{
      'location': selectedLocationFilter.value,
      'jobType': selectedJobTypeFilter.value,
      'salaryBand': selectedSalaryFilter.value,
      'experience': selectedExperienceFilter.value,
      'workMode': selectedWorkModeFilter.value,
      'industry': selectedIndustryFilter.value,
      'company': selectedCompanyFilter.value,
      'datePosted': selectedDatePostedFilter.value,
      'remoteOnly': remoteOnlyFilter.value,
      'nearbyOnly': nearbyJobsFilter.value,
      'salaryStart': salaryRangeFilter.value.start,
      'salaryEnd': salaryRangeFilter.value.end,
      'skills': selectedSkillFilters.toList(),
      'recentSearches': recentSearches.toList(),
    });
  }

  void _restoreProfile() {
    final UserProfileModel? storedProfile = _storage.getProfile();
    if (storedProfile == null) {
      return;
    }
    nameController.text = storedProfile.name;
    dobController.text = storedProfile.dob;
    locationController.text = storedProfile.location;
    profileImagePath.value = storedProfile.profileImagePath;
    highestQualificationController.text = storedProfile.highestQualification;
    degreeController.text = storedProfile.degree;
    fieldOfStudyController.text = storedProfile.fieldOfStudy;
    collegeController.text = storedProfile.collegeName;
    yearOfPassingController.text = storedProfile.yearOfPassing;
    selectedSkills.assignAll(storedProfile.skills);
    final String normalizedQualification =
        storedProfile.highestQualification.trim().isEmpty
        ? 'Other'
        : storedProfile.highestQualification.trim();
    final EducationType restoredType = EducationTypeX.fromLabel(
      normalizedQualification,
    );
    final Map<String, String> restoredFields = <String, String>{
      'degreeType': storedProfile.degree,
      'major': storedProfile.fieldOfStudy,
      'collegeName': storedProfile.collegeName,
      'passedOutYear': storedProfile.yearOfPassing,
    }..removeWhere((String _, String value) => value.trim().isEmpty);
    if (restoredFields.isNotEmpty || storedProfile.highestQualification.isNotEmpty) {
      educationEntries.assignAll(<EducationProfileEntry>[
        EducationProfileEntry(
          id: 'legacy-profile',
          type: restoredType,
          fields: restoredFields,
          skills: storedProfile.skills,
        ),
      ]);
      selectedEducationType.value = restoredType;
      educationTypeController.text = restoredType.label;
    }
    isFresher.value = storedProfile.isFresher;
    companyController.text = storedProfile.experienceCompany;
    roleController.text = storedProfile.experienceRole;
    yearsController.text = storedProfile.experienceYears;
    currentCtcController.text = storedProfile.currentCtc;
    experienceCertificatePath.value = storedProfile.experienceCertificatePath;
    experienceNotesController.text = storedProfile.experienceNotes;
    resumePath.value = storedProfile.resumePath;
  }

  void _bindListeners() {
    final List<TextEditingController> controllers = <TextEditingController>[
      nameController,
      dobController,
      locationController,
      highestQualificationController,
      degreeController,
      fieldOfStudyController,
      collegeController,
      yearOfPassingController,
      companyController,
      roleController,
      yearsController,
      currentCtcController,
      experienceNotesController,
    ];
    for (final TextEditingController controller in controllers) {
      controller.addListener(_recalculateProfileStrength);
    }
    nameController.addListener(_updateGreetingName);
    skillSearchController.addListener(() {
      skillSearchQuery.value = skillSearchController.text.trim();
    });
    highestQualificationController.addListener(() {
      final List<String> degrees = degreeOptions;
      if (degrees.isNotEmpty && !degrees.contains(degreeController.text)) {
        degreeController.clear();
      }
      _recalculateProfileStrength();
    });
    ever<List<String>>(selectedSkills, (_) => _recalculateProfileStrength());
    ever<List<EducationProfileEntry>>(
      educationEntries,
      (_) => _recalculateProfileStrength(),
    );
    ever<bool>(isFresher, (_) => _recalculateProfileStrength());
    ever<String>(resumePath, (_) => _recalculateProfileStrength());
    ever<String>(profileImagePath, (_) => _recalculateProfileStrength());
  }

  void _updateGreetingName() {
    final String name = nameController.text.trim();
    greetingName.value = name.isEmpty ? 'Arun' : name.split(' ').first;
    profileDisplayName.value = name.isEmpty ? 'Job Seeker' : name;
  }

  void _recalculateProfileStrength() {
    profileStrength.value = calculateProfileStrengthFromData(
      name: nameController.text,
      dob: dobController.text,
      location: locationController.text,
      profileImagePath: profileImagePath.value,
      highestQualification: highestQualificationController.text,
      degree: degreeController.text,
      fieldOfStudy: fieldOfStudyController.text,
      collegeName: collegeController.text,
      yearOfPassing: yearOfPassingController.text,
      skills: selectedSkills,
      isFresher: isFresher.value,
      experienceCompany: companyController.text,
      experienceRole: roleController.text,
      experienceYears: yearsController.text,
      resumePath: resumePath.value,
    );
  }

  int calculateProfileStrength({
    required String name,
    required String dob,
    required String location,
    required String profileImagePath,
    required String highestQualification,
    required String degree,
    required String fieldOfStudy,
    required String collegeName,
    required String yearOfPassing,
    required List<String> skills,
    required bool isFresher,
    required String experienceCompany,
    required String experienceRole,
    required String experienceYears,
    required String resumePath,
  }) {
    return calculateProfileStrengthFromData(
      name: name,
      dob: dob,
      location: location,
      profileImagePath: profileImagePath,
      highestQualification: highestQualification,
      degree: degree,
      fieldOfStudy: fieldOfStudy,
      collegeName: collegeName,
      yearOfPassing: yearOfPassing,
      skills: skills,
      isFresher: isFresher,
      experienceCompany: experienceCompany,
      experienceRole: experienceRole,
      experienceYears: experienceYears,
      resumePath: resumePath,
    );
  }
  int calculateProfileStrengthFromData({
    required String name,
    required String dob,
    required String location,
    required String profileImagePath,
    required String highestQualification,
    required String degree,
    required String fieldOfStudy,
    required String collegeName,
    required String yearOfPassing,
    required List<String> skills,
    required bool isFresher,
    required String experienceCompany,
    required String experienceRole,
    required String experienceYears,
    required String resumePath,
  }) {
    int score = 0;
    if (name.trim().isNotEmpty) score += 8;
    if (dob.trim().isNotEmpty) score += 6;
    if (location.trim().isNotEmpty) score += 8;
    if (profileImagePath.trim().isNotEmpty) score += 8;

    if (highestQualification.trim().isNotEmpty) score += 5;
    if (degree.trim().isNotEmpty) score += 5;
    if (fieldOfStudy.trim().isNotEmpty) score += 5;
    if (collegeName.trim().isNotEmpty) score += 5;
    if (yearOfPassing.trim().isNotEmpty) score += 5;

    score += (skills.length * 2).clamp(0, 10);

    if (isFresher) {
      if (resumePath.trim().isNotEmpty) {
        score += 35;
      }
    } else {
      if (resumePath.trim().isNotEmpty) score += 12;
      if (experienceCompany.trim().isNotEmpty) score += 8;
      if (experienceRole.trim().isNotEmpty) score += 8;
      if (experienceYears.trim().isNotEmpty) score += 7;
    }

    return score.clamp(0, 100);
  }

  void updateSearch(String value) {
    searchQuery.value = value;
    if (value.trim().isEmpty) {
      return;
    }
    addRecentSearch(value.trim());
  }

  void updateLocationFilter(String value) =>
      selectedLocationFilter.value = value;

  void updateJobTypeFilter(String value) => selectedJobTypeFilter.value = value;

  void updateSalaryFilter(String value) => selectedSalaryFilter.value = value;

  void updateExperienceFilter(String value) =>
      selectedExperienceFilter.value = value;

  void updateWorkModeFilter(String value) =>
      selectedWorkModeFilter.value = value;

  void updateIndustryFilter(String value) =>
      selectedIndustryFilter.value = value;

  void updateCompanyFilter(String value) => selectedCompanyFilter.value = value;

  void updateDatePostedFilter(String value) =>
      selectedDatePostedFilter.value = value;

  void updateRemoteOnly(bool value) => remoteOnlyFilter.value = value;

  void updateNearbyOnly(bool value) => nearbyJobsFilter.value = value;

  void updateSalaryRange(RangeValues values) =>
      salaryRangeFilter.value = values;

  void toggleSkillFilter(String skill) {
    if (selectedSkillFilters.contains(skill)) {
      selectedSkillFilters.remove(skill);
      return;
    }
    selectedSkillFilters.add(skill);
  }

  void addRecentSearch(String value) {
    recentSearches.remove(value);
    recentSearches.insert(0, value);
    if (recentSearches.length > 8) {
      recentSearches.removeRange(8, recentSearches.length);
    }
  }

  void toggleBookmark(String jobId) {
    if (bookmarkedJobIds.contains(jobId)) {
      bookmarkedJobIds.remove(jobId);
      return;
    }
    bookmarkedJobIds.add(jobId);
  }

  void applyAdvancedFilters() {
    saveFilterPreferences();
  }

  void resetFilters() {
    selectedLocationFilter.value = 'Any';
    selectedJobTypeFilter.value = 'Any';
    selectedSalaryFilter.value = 'Any';
    selectedExperienceFilter.value = 'Any';
    selectedWorkModeFilter.value = 'Any';
    selectedIndustryFilter.value = 'Any';
    selectedCompanyFilter.value = 'Any';
    selectedDatePostedFilter.value = 'Any';
    remoteOnlyFilter.value = false;
    nearbyJobsFilter.value = false;
    salaryRangeFilter.value = const RangeValues(0, 200000);
    selectedSkillFilters.clear();
    searchQuery.value = '';
    saveFilterPreferences();
  }

  int statusCount(ApplicationStatus status) {
    return applications
        .where((ApplicationModel item) => item.status == status)
        .length;
  }

  JobModel resolveJobForApplication(ApplicationModel application) {
    try {
      return jobs.firstWhere((JobModel item) => item.id == application.jobId);
    } catch (_) {
      try {
        return jobs.firstWhere(
          (JobModel item) =>
              item.title == application.jobTitle &&
              item.company == application.company,
        );
      } catch (_) {
        return JobModel(
          id: application.jobId,
          title: application.jobTitle,
          company: application.company,
          location: 'Location not specified',
          salaryRange: 'Salary not disclosed',
          jobType: 'Full Time',
          description:
              'Detailed description for this job is currently unavailable.',
          skills: <String>['Communication'],
        );
      }
    }
  }

  Future<void> openResumeDocument(String path) async {
    if (path.trim().isEmpty) {
      Get.snackbar('Resume', 'No resume available to open');
      return;
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      final Uri uri = Uri.parse(path);
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        Get.snackbar('Open Failed', 'Unable to open resume link');
      }
      return;
    }
    final OpenResult result = await OpenFilex.open(path);
    if (result.type != ResultType.done) {
      Get.snackbar('Open Failed', 'No app found to open this resume');
    }
  }

  int get activeFilterCount {
    int count = 0;
    if (selectedLocationFilter.value != 'Any') count++;
    if (selectedJobTypeFilter.value != 'Any') count++;
    if (selectedSalaryFilter.value != 'Any') count++;
    if (selectedExperienceFilter.value != 'Any') count++;
    if (selectedWorkModeFilter.value != 'Any') count++;
    if (selectedIndustryFilter.value != 'Any') count++;
    if (selectedCompanyFilter.value != 'Any') count++;
    if (selectedDatePostedFilter.value != 'Any') count++;
    if (remoteOnlyFilter.value) count++;
    if (nearbyJobsFilter.value) count++;
    if (selectedSkillFilters.isNotEmpty) count++;
    if (salaryRangeFilter.value != const RangeValues(0, 200000)) count++;
    return count;
  }

  void toggleSkill(String skill) {
    final String normalized = skill.trim();
    if (normalized.isEmpty) {
      return;
    }
    final int existingIndex = selectedSkills.indexWhere(
      (String item) => item.toLowerCase() == normalized.toLowerCase(),
    );
    if (existingIndex >= 0) {
      selectedSkills.removeAt(existingIndex);
      return;
    }
    selectedSkills.add(normalized);
  }

  Future<void> pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) {
      return;
    }
    profileImagePath.value = file.path;
  }

  Future<void> pickResume() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['pdf'],
    );
    if (result == null || result.files.single.path == null) {
      return;
    }
    resumePath.value = result.files.single.path!;
  }

  Future<void> pickExperienceCertificate() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.single.path == null) {
      return;
    }
    experienceCertificatePath.value = result.files.single.path!;
  }

  bool validateCurrentStep() {
    if (setupStep.value == 0) {
      if (!(basicInfoFormKey.currentState?.validate() ?? false)) {
        return false;
      }
      return profileImagePath.value.isNotEmpty;
    }
    if (setupStep.value == 1) {
      if (educationEntries.isEmpty) {
        return false;
      }
      final bool hasSchoolEntry = educationEntries.any(
        (EducationProfileEntry entry) => entry.type == EducationType.sslc,
      );
      if (!hasSchoolEntry) {
        return true;
      }
      return educationEntries
          .where((EducationProfileEntry entry) => entry.type == EducationType.sslc)
          .every((EducationProfileEntry entry) => entry.preferredJobType.isNotEmpty);
    }
    if (setupStep.value == 2) {
      return selectedSkills.isNotEmpty;
    }
    if (!(experienceFormKey.currentState?.validate() ?? false)) {
      return false;
    }
    if (resumePath.value.isEmpty) {
      return false;
    }
    return true;
  }

  Future<void> saveProfile() async {
    isSavingProfile.value = true;
    _syncLegacyEducationFields();
    try {
      final UserProfileModel profile = UserProfileModel(
        name: nameController.text.trim(),
        dob: dobController.text.trim(),
        location: locationController.text.trim(),
        profileImagePath: profileImagePath.value,
        highestQualification: highestQualificationController.text.trim(),
        degree: degreeController.text.trim(),
        fieldOfStudy: fieldOfStudyController.text.trim(),
        collegeName: collegeController.text.trim(),
        yearOfPassing: yearOfPassingController.text.trim(),
        skills: selectedSkills.toList(),
        isFresher: isFresher.value,
        experienceCompany: companyController.text.trim(),
        experienceRole: roleController.text.trim(),
        experienceYears: yearsController.text.trim(),
        currentCtc: currentCtcController.text.trim(),
        experienceCertificatePath: experienceCertificatePath.value,
        experienceNotes: experienceNotesController.text.trim(),
        resumePath: resumePath.value,
      );
      await _storage.setProfile(profile);
    } finally {
      isSavingProfile.value = false;
    }
  }

  Future<bool> applyToJob({
    required JobModel job,
    required String coverLetter,
  }) async {
    if (!_subscriptionController.canApply) {
      return false;
    }
    final ApplicationModel application = ApplicationModel(
      jobId: job.id,
      jobTitle: job.title,
      company: job.company,
      appliedAt: DateTime.now(),
      status: ApplicationStatus.applied,
      resumePath: resumePath.value,
      coverLetter: coverLetter,
    );
    applications.insert(0, application);
    await _subscriptionController.consumeApply();
    await _storage.setApplications(applications.toList());
    return true;
  }

  Future<void> addMessage(String message) async {
    messages.add(<String, String>{
      'from': 'me',
      'text': message,
      'time': 'Now',
    });
  }

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  @override
  void onClose() {
    nameController.dispose();
    dobController.dispose();
    locationController.dispose();
    collegeController.dispose();
    companyController.dispose();
    roleController.dispose();
    yearsController.dispose();
    currentCtcController.dispose();
    experienceNotesController.dispose();
    highestQualificationController.dispose();
    degreeController.dispose();
    fieldOfStudyController.dispose();
    yearOfPassingController.dispose();
    educationTypeController.dispose();
    skillSearchController.dispose();
    otherSkillController.dispose();
    for (final TextEditingController controller in educationFieldControllers.values) {
      controller.dispose();
    }
    locationFocusNode.dispose();
    highestQualificationFocusNode.dispose();
    degreeFocusNode.dispose();
    fieldFocusNode.dispose();
    yearFocusNode.dispose();
    super.onClose();
  }
}
