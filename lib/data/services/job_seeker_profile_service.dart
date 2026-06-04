import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/job_seeker_profile_detail_model.dart';
import 'local_storage_service.dart';

class JobSeekerProfileService {
  JobSeekerProfileService({LocalStorageService? storage})
    : _storage = storage ?? LocalStorageService.instance,
      _auth = FirebaseAuth.instance,
      _firestore = FirebaseFirestore.instance,
      _storageBucket = FirebaseStorage.instance;

  final LocalStorageService _storage;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storageBucket;

  Future<JobSeekerProfileDetailModel?> getCachedProfile() async {
    return _storage.getJobSeekerProfileDetail();
  }

  Future<void> saveProfile(JobSeekerProfileDetailModel profile) async {
    await _storage.setJobSeekerProfileDetail(profile);
  }

  Future<void> saveDraft(JobSeekerProfileDetailModel profile) async {
    await _storage.setJobSeekerProfileDetail(profile);
  }

  Future<String> uploadProfileImage(String filePath) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        return filePath;
      }
      final Reference ref = _storageBucket
          .ref()
          .child('job_seekers/${user.uid}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(File(filePath));
      return await ref.getDownloadURL();
    } catch (_) {
      return filePath;
    }
  }

  Future<String> uploadResume(String filePath) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        return filePath;
      }
      final Reference ref = _storageBucket
          .ref()
          .child('job_seekers/${user.uid}/resume_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await ref.putFile(File(filePath));
      return await ref.getDownloadURL();
    } catch (_) {
      return filePath;
    }
  }

  Future<void> syncProfileToRemote(JobSeekerProfileDetailModel profile) async {
    try {
      final String uid = _auth.currentUser?.uid.isNotEmpty == true
          ? _auth.currentUser!.uid
          : profile.uid;
      if (uid.isEmpty) {
        return;
      }
      await _firestore
          .collection('job_seeker_profiles')
          .doc(uid)
          .set(profile.toJson(), SetOptions(merge: true));
    } catch (_) {
      // Keep local mode working even when Firebase isn't configured.
    }
  }

  Future<JobSeekerProfileDetailModel?> syncProfileFromRemote(String uid) async {
    try {
      final String resolvedUid = _auth.currentUser?.uid.isNotEmpty == true
          ? _auth.currentUser!.uid
          : uid;
      if (resolvedUid.isEmpty) {
        return null;
      }
      final DocumentSnapshot<Map<String, dynamic>> doc = await _firestore
          .collection('job_seeker_profiles')
          .doc(resolvedUid)
          .get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return JobSeekerProfileDetailModel.fromJson(doc.data()!);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getSavedJobFilters() async {
    return _storage.getJobFilterPreferences();
  }

  Future<void> saveJobFilters(Map<String, dynamic> filters) async {
    await _storage.setJobFilterPreferences(filters);
  }
}
