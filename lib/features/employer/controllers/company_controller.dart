import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/validators.dart';
import '../../../data/models/company_profile_model.dart';
import '../../../data/services/local_storage_service.dart';

class CompanyController extends GetxController {
  final LocalStorageService _storage = LocalStorageService.instance;

  final GlobalKey<FormState> basicFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> detailsFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> contactFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> extrasFormKey = GlobalKey<FormState>();

  final TextEditingController companyNameController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController hrNameController = TextEditingController();
  final TextEditingController hrEmailController = TextEditingController();
  final TextEditingController hrPhoneController = TextEditingController();
  final TextEditingController gstController = TextEditingController();
  final TextEditingController cinController = TextEditingController();

  final RxInt setupStep = 0.obs;
  final RxInt profileStrength = 0.obs;

  final RxString logoPath = ''.obs;
  final RxList<String> officeImagePaths = <String>[].obs;

  final RxnString selectedIndustry = RxnString();
  final RxnString selectedCompanyType = RxnString();
  final RxnString selectedYear = RxnString();
  final RxnString selectedEmployeeCount = RxnString();
  final RxnString selectedRevenue = RxnString();
  final RxnString selectedWorkType = RxnString();

  final RxList<String> selectedBenefits = <String>[].obs;

  final List<String> industryTypes = const <String>[
    'IT / Software',
    'Manufacturing',
    'Finance',
    'Healthcare',
    'Education',
    'E-commerce',
    'Construction',
    'Other',
  ];

  final List<String> companyTypes = const <String>[
    'Startup',
    'Private Ltd',
    'Public Ltd',
    'MNC',
    'Government',
  ];

  final List<String> employeeCountOptions = const <String>[
    '1-10',
    '11-50',
    '51-200',
    '201-500',
    '500+',
  ];

  final List<String> annualRevenueOptions = const <String>[
    '< INR 1 Cr',
    'INR 1 Cr - INR 10 Cr',
    'INR 10 Cr - INR 50 Cr',
    'INR 50 Cr - INR 100 Cr',
    'INR 100 Cr+',
  ];

  final List<String> workTypeOptions = const <String>[
    'On-site',
    'Remote',
    'Hybrid',
  ];

  final List<String> benefitOptions = const <String>[
    'Health Insurance',
    'Paid Leave',
    'Flexible Hours',
    'Bonus',
    'Work From Home',
  ];

  final List<String> cityOptions = const <String>[
    'Bengaluru',
    'Chennai',
    'Coimbatore',
    'Hyderabad',
    'Pune',
    'Mumbai',
    'Delhi',
    'Noida',
    'Kolkata',
    'Ahmedabad',
    'Jaipur',
    'Kochi',
    'Indore',
    'Lucknow',
  ];

  List<String> get establishmentYears {
    final int current = DateTime.now().year;
    return List<String>.generate(current - 1979, (int i) => '${1980 + i}')
        .reversed
        .toList();
  }

  bool get hasProfile => _storage.getCompanyProfile() != null;

  String? get companyName => companyNameController.text.trim().isEmpty
      ? null
      : companyNameController.text.trim();

  bool get basicComplete {
    return companyNameController.text.trim().isNotEmpty &&
        logoPath.value.isNotEmpty &&
        selectedIndustry.value != null &&
        selectedCompanyType.value != null;
  }

  bool get detailsComplete {
    return selectedYear.value != null &&
        selectedEmployeeCount.value != null &&
        selectedRevenue.value != null &&
        websiteController.text.trim().isNotEmpty &&
        descriptionController.text.trim().isNotEmpty;
  }

  bool get contactComplete {
    return locationController.text.trim().isNotEmpty &&
        hrNameController.text.trim().isNotEmpty &&
        Validators.email(hrEmailController.text.trim()) == null &&
        Validators.phone(hrPhoneController.text.trim()) == null;
  }

  bool get extrasComplete {
    return selectedWorkType.value != null &&
        selectedBenefits.isNotEmpty &&
        officeImagePaths.isNotEmpty;
  }

  void _recalculateStrength() {
    int score = 0;
    if (basicComplete) score += 25;
    if (detailsComplete) score += 25;
    if (contactComplete) score += 25;
    if (extrasComplete) score += 25;
    profileStrength.value = score;
  }

  Iterable<String> citySuggestions(String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return cityOptions.take(8);
    }
    final List<String> starts = cityOptions
        .where((String city) => city.toLowerCase().startsWith(normalized))
        .toList();
    final List<String> contains = cityOptions
        .where(
          (String city) =>
              city.toLowerCase().contains(normalized) &&
              !city.toLowerCase().startsWith(normalized),
        )
        .toList();
    return <String>[...starts, ...contains];
  }

  void toggleBenefit(String benefit) {
    if (selectedBenefits.contains(benefit)) {
      selectedBenefits.remove(benefit);
    } else {
      selectedBenefits.add(benefit);
    }
    _recalculateStrength();
  }

  Future<void> pickLogo() async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) {
      return;
    }
    logoPath.value = file.path;
    _recalculateStrength();
  }

  Future<void> pickOfficeImages() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result == null) {
      return;
    }
    final List<String> files = result.paths
        .whereType<String>()
        .where((String path) => path.isNotEmpty)
        .toList();
    if (files.isEmpty) {
      return;
    }
    officeImagePaths.assignAll(files);
    _recalculateStrength();
  }

  bool validateCurrentStep() {
    if (setupStep.value == 0) {
      final bool formValid = basicFormKey.currentState?.validate() ?? false;
      return formValid && basicComplete;
    }
    if (setupStep.value == 1) {
      final bool formValid = detailsFormKey.currentState?.validate() ?? false;
      return formValid && detailsComplete;
    }
    if (setupStep.value == 2) {
      final bool formValid = contactFormKey.currentState?.validate() ?? false;
      return formValid && contactComplete;
    }
    final bool formValid = extrasFormKey.currentState?.validate() ?? false;
    return formValid && extrasComplete;
  }

  void nextStep() {
    if (!validateCurrentStep()) {
      Get.snackbar('Incomplete', 'Please fill all required fields');
      return;
    }
    if (setupStep.value < 3) {
      setupStep.value = setupStep.value + 1;
    }
  }

  void previousStep() {
    if (setupStep.value > 0) {
      setupStep.value = setupStep.value - 1;
    }
  }

  Future<void> saveProfile() async {
    final CompanyProfileModel profile = CompanyProfileModel(
      companyName: companyNameController.text.trim(),
      companyLogoPath: logoPath.value,
      industryType: selectedIndustry.value ?? '',
      companyType: selectedCompanyType.value ?? '',
      yearOfEstablishment: selectedYear.value ?? '',
      employeeCount: selectedEmployeeCount.value ?? '',
      annualRevenue: selectedRevenue.value ?? '',
      website: websiteController.text.trim(),
      description: descriptionController.text.trim(),
      headOfficeCity: locationController.text.trim(),
      hrName: hrNameController.text.trim(),
      hrEmail: hrEmailController.text.trim(),
      hrPhone: hrPhoneController.text.trim(),
      gstNumber: gstController.text.trim(),
      cinNumber: cinController.text.trim(),
      workType: selectedWorkType.value ?? '',
      benefits: selectedBenefits.toList(),
      officeImagePaths: officeImagePaths.toList(),
    );
    await _storage.setCompanyProfile(profile);
    _recalculateStrength();
  }

  void _restore() {
    final CompanyProfileModel? profile = _storage.getCompanyProfile();
    if (profile == null) {
      _recalculateStrength();
      return;
    }
    companyNameController.text = profile.companyName;
    logoPath.value = profile.companyLogoPath;
    selectedIndustry.value = profile.industryType.isEmpty
        ? null
        : profile.industryType;
    selectedCompanyType.value = profile.companyType.isEmpty
        ? null
        : profile.companyType;
    selectedYear.value = profile.yearOfEstablishment.isEmpty
        ? null
        : profile.yearOfEstablishment;
    selectedEmployeeCount.value = profile.employeeCount.isEmpty
        ? null
        : profile.employeeCount;
    selectedRevenue.value = profile.annualRevenue.isEmpty
        ? null
        : profile.annualRevenue;
    websiteController.text = profile.website;
    descriptionController.text = profile.description;
    locationController.text = profile.headOfficeCity;
    hrNameController.text = profile.hrName;
    hrEmailController.text = profile.hrEmail;
    hrPhoneController.text = profile.hrPhone;
    gstController.text = profile.gstNumber;
    cinController.text = profile.cinNumber;
    selectedWorkType.value =
        profile.workType.isEmpty ? null : profile.workType;
    selectedBenefits.assignAll(profile.benefits);
    officeImagePaths.assignAll(profile.officeImagePaths);
    _recalculateStrength();
  }

  void _bindStrengthListeners() {
    final List<TextEditingController> controllers = <TextEditingController>[
      companyNameController,
      websiteController,
      descriptionController,
      locationController,
      hrNameController,
      hrEmailController,
      hrPhoneController,
      gstController,
      cinController,
    ];
    for (final TextEditingController controller in controllers) {
      controller.addListener(_recalculateStrength);
    }
    ever<String?>(selectedIndustry, (_) => _recalculateStrength());
    ever<String?>(selectedCompanyType, (_) => _recalculateStrength());
    ever<String?>(selectedYear, (_) => _recalculateStrength());
    ever<String?>(selectedEmployeeCount, (_) => _recalculateStrength());
    ever<String?>(selectedRevenue, (_) => _recalculateStrength());
    ever<String?>(selectedWorkType, (_) => _recalculateStrength());
    ever<List<String>>(selectedBenefits, (_) => _recalculateStrength());
    ever<List<String>>(officeImagePaths, (_) => _recalculateStrength());
    ever<String>(logoPath, (_) => _recalculateStrength());
  }

  @override
  void onInit() {
    super.onInit();
    _bindStrengthListeners();
    _restore();
  }

  @override
  void onClose() {
    companyNameController.dispose();
    websiteController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    hrNameController.dispose();
    hrEmailController.dispose();
    hrPhoneController.dispose();
    gstController.dispose();
    cinController.dispose();
    super.onClose();
  }
}
