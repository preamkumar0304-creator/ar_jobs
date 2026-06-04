import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/application_model.dart';
import '../models/company_profile_model.dart';
import '../models/job_seeker_profile_detail_model.dart';
import '../models/job_model.dart';
import '../models/user_profile_model.dart';

class LocalStorageService {
  LocalStorageService._();
  static final LocalStorageService instance = LocalStorageService._();

  static const String _roleKey = 'role';
  static const String _planIdKey = 'plan_id';
  static const String _remainingApplyKey = 'remaining_apply';
  static const String _planActivatedAtKey = 'plan_activated_at';
  static const String _planExpiresAtKey = 'plan_expires_at';
  static const String _applicationsKey = 'applications';
  static const String _profileKey = 'profile';

  static const String _employerPlanIdKey = 'employer_plan_id';
  static const String _employerRemainingPostsKey = 'employer_remaining_posts';
  static const String _employerPlanActivatedAtKey =
      'employer_plan_activated_at';
  static const String _employerPlanExpiresAtKey = 'employer_plan_expires_at';
  static const String _companyProfileKey = 'company_profile';
  static const String _employerJobsKey = 'employer_jobs';
  static const String _jobSeekerProfileDetailKey = 'job_seeker_profile_detail';
  static const String _jobFilterPreferenceKey = 'job_filter_preferences';

  Box<dynamic>? _box;

  Future<void> init() async {
    if (Hive.isBoxOpen(AppConstants.storageBox)) {
      _box = Hive.box<dynamic>(AppConstants.storageBox);
      return;
    }
    _box = await Hive.openBox<dynamic>(AppConstants.storageBox);
  }

  bool get _isReady => _box != null;

  UserRole? getRole() {
    if (!_isReady) return null;
    final String? value = _box!.get(_roleKey) as String?;
    if (value == null) {
      return null;
    }
    return UserRoleX.fromValue(value);
  }

  Future<void> setRole(UserRole role) async {
    if (!_isReady) return;
    await _box!.put(_roleKey, role.value);
  }

  String? getPlanId() {
    if (!_isReady) return null;
    return _box!.get(_planIdKey) as String?;
  }

  Future<void> setPlan(String planId) async {
    if (!_isReady) return;
    await _box!.put(_planIdKey, planId);
  }

  int? getRemainingApplyCount() {
    if (!_isReady) return null;
    return _box!.get(_remainingApplyKey) as int?;
  }

  Future<void> setRemainingApplyCount(int count) async {
    if (!_isReady) return;
    await _box!.put(_remainingApplyKey, count);
  }

  DateTime? getPlanActivatedAt() {
    if (!_isReady) return null;
    final String? value = _box!.get(_planActivatedAtKey) as String?;
    if (value == null || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  DateTime? getPlanExpiresAt() {
    if (!_isReady) return null;
    final String? value = _box!.get(_planExpiresAtKey) as String?;
    if (value == null || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  Future<void> setPlanActivation({
    required DateTime activatedAt,
    required DateTime expiresAt,
  }) async {
    if (!_isReady) return;
    await _box!.put(_planActivatedAtKey, activatedAt.toIso8601String());
    await _box!.put(_planExpiresAtKey, expiresAt.toIso8601String());
  }

  Future<void> clearPlanActivation() async {
    if (!_isReady) return;
    await _box!.delete(_planActivatedAtKey);
    await _box!.delete(_planExpiresAtKey);
  }

  String? getEmployerPlanId() {
    if (!_isReady) return null;
    return _box!.get(_employerPlanIdKey) as String?;
  }

  Future<void> setEmployerPlan(String planId) async {
    if (!_isReady) return;
    await _box!.put(_employerPlanIdKey, planId);
  }

  int? getEmployerRemainingPosts() {
    if (!_isReady) return null;
    return _box!.get(_employerRemainingPostsKey) as int?;
  }

  Future<void> setEmployerRemainingPosts(int count) async {
    if (!_isReady) return;
    await _box!.put(_employerRemainingPostsKey, count);
  }

  DateTime? getEmployerPlanActivatedAt() {
    if (!_isReady) return null;
    final String? value = _box!.get(_employerPlanActivatedAtKey) as String?;
    if (value == null || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  DateTime? getEmployerPlanExpiresAt() {
    if (!_isReady) return null;
    final String? value = _box!.get(_employerPlanExpiresAtKey) as String?;
    if (value == null || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  Future<void> setEmployerPlanActivation({
    required DateTime activatedAt,
    required DateTime expiresAt,
  }) async {
    if (!_isReady) return;
    await _box!.put(_employerPlanActivatedAtKey, activatedAt.toIso8601String());
    await _box!.put(_employerPlanExpiresAtKey, expiresAt.toIso8601String());
  }

  Future<void> clearEmployerPlanActivation() async {
    if (!_isReady) return;
    await _box!.delete(_employerPlanActivatedAtKey);
    await _box!.delete(_employerPlanExpiresAtKey);
  }

  List<ApplicationModel> getApplications() {
    if (!_isReady) return <ApplicationModel>[];
    final List<dynamic> raw =
        _box!.get(_applicationsKey) as List<dynamic>? ?? <dynamic>[];
    return raw
        .map(
          (e) => ApplicationModel.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<void> setApplications(List<ApplicationModel> applications) async {
    if (!_isReady) return;
    await _box!.put(
      _applicationsKey,
      applications.map((e) => e.toJson()).toList(),
    );
  }

  UserProfileModel? getProfile() {
    if (!_isReady) return null;
    final Map<dynamic, dynamic>? raw =
        _box!.get(_profileKey) as Map<dynamic, dynamic>?;
    if (raw == null) {
      return null;
    }
    return UserProfileModel.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> setProfile(UserProfileModel profile) async {
    if (!_isReady) return;
    await _box!.put(_profileKey, profile.toJson());
  }

  CompanyProfileModel? getCompanyProfile() {
    if (!_isReady) return null;
    final Map<dynamic, dynamic>? raw =
        _box!.get(_companyProfileKey) as Map<dynamic, dynamic>?;
    if (raw == null) {
      return null;
    }
    return CompanyProfileModel.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> setCompanyProfile(CompanyProfileModel profile) async {
    if (!_isReady) return;
    await _box!.put(_companyProfileKey, profile.toJson());
  }

  List<JobModel> getEmployerJobs() {
    if (!_isReady) return <JobModel>[];
    final List<dynamic> raw =
        _box!.get(_employerJobsKey) as List<dynamic>? ?? <dynamic>[];
    return raw
        .map((e) => JobModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> setEmployerJobs(List<JobModel> jobs) async {
    if (!_isReady) return;
    await _box!.put(_employerJobsKey, jobs.map((e) => e.toJson()).toList());
  }

  JobSeekerProfileDetailModel? getJobSeekerProfileDetail() {
    if (!_isReady) return null;
    final Map<dynamic, dynamic>? raw =
        _box!.get(_jobSeekerProfileDetailKey) as Map<dynamic, dynamic>?;
    if (raw == null) {
      return null;
    }
    return JobSeekerProfileDetailModel.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> setJobSeekerProfileDetail(
    JobSeekerProfileDetailModel profile,
  ) async {
    if (!_isReady) return;
    await _box!.put(_jobSeekerProfileDetailKey, profile.toJson());
  }

  Map<String, dynamic>? getJobFilterPreferences() {
    if (!_isReady) return null;
    final Map<dynamic, dynamic>? raw =
        _box!.get(_jobFilterPreferenceKey) as Map<dynamic, dynamic>?;
    if (raw == null) {
      return null;
    }
    return Map<String, dynamic>.from(raw);
  }

  Future<void> setJobFilterPreferences(Map<String, dynamic> preferences) async {
    if (!_isReady) return;
    await _box!.put(_jobFilterPreferenceKey, preferences);
  }
}

