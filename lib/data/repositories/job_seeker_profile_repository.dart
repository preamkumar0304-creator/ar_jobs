import '../models/job_seeker_profile_detail_model.dart';
import '../services/job_seeker_profile_service.dart';

class JobSeekerProfileRepository {
  JobSeekerProfileRepository({JobSeekerProfileService? service})
    : _service = service ?? JobSeekerProfileService();

  final JobSeekerProfileService _service;

  Future<JobSeekerProfileDetailModel?> fetchProfile() async {
    return _service.getCachedProfile();
  }

  Future<void> upsertProfile(JobSeekerProfileDetailModel profile) async {
    await _service.saveProfile(profile);
  }

  Future<void> saveDraft(JobSeekerProfileDetailModel profile) async {
    await _service.saveDraft(profile);
  }

  Future<String> uploadProfileImage(String filePath) async {
    return _service.uploadProfileImage(filePath);
  }

  Future<String> uploadResume(String filePath) async {
    return _service.uploadResume(filePath);
  }

  Future<void> syncToRemote(JobSeekerProfileDetailModel profile) async {
    await _service.syncProfileToRemote(profile);
  }

  Future<JobSeekerProfileDetailModel?> syncFromRemote(String uid) async {
    return _service.syncProfileFromRemote(uid);
  }

  Future<Map<String, dynamic>?> fetchSavedJobFilters() async {
    return _service.getSavedJobFilters();
  }

  Future<void> saveJobFilters(Map<String, dynamic> filters) async {
    await _service.saveJobFilters(filters);
  }
}
