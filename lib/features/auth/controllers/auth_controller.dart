import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/services/local_storage_service.dart';
import '../../../routes/app_routes.dart';
import '../../job_seeker/controllers/job_seeker_controller.dart';

class AuthController extends GetxController {
  final LocalStorageService _storage = LocalStorageService.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  final Rxn<UserRole> selectedRole = Rxn<UserRole>();
  final RxBool isGoogleLoading = false.obs;
  final RxBool isEmailLoading = false.obs;
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String? validateEmail(String? value) => Validators.email(value);
  String? validatePassword(String? value) {
    final String? required = Validators.required(value, field: 'Password');
    if (required != null) {
      return required;
    }
    if ((value ?? '').trim().length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  void setRole(UserRole role) {
    selectedRole.value = role;
  }

  Future<void> continueWithEmail() async {
    if (!(loginFormKey.currentState?.validate() ?? false)) {
      return;
    }
    if (selectedRole.value == null) {
      Get.snackbar('Select Role', 'Please choose Job Seeker or Employer');
      return;
    }
    if (isEmailLoading.value) {
      return;
    }
    isEmailLoading.value = true;
    try {
      final UserCredential authResult = await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      await _seedProfileFromAuthUser(authResult.user);
      await _storage.setRole(selectedRole.value!);
      _continueForSelectedRole();
    } on FirebaseAuthException catch (error) {
      Get.snackbar('Email Login Failed', _emailErrorMessage(error));
    } catch (_) {
      Get.snackbar('Email Login Failed', 'Unable to login right now.');
    } finally {
      isEmailLoading.value = false;
    }
  }

  Future<void> continueWithGoogle() async {
    if (selectedRole.value == null) {
      Get.snackbar('Select Role', 'Please choose Job Seeker or Employer');
      return;
    }
    if (isGoogleLoading.value) {
      return;
    }
    isGoogleLoading.value = true;
    try {
      await _googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return;
      }
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      if (googleAuth.idToken == null && googleAuth.accessToken == null) {
        throw FirebaseAuthException(
          code: 'google-token-missing',
          message: 'Google token is missing for this app configuration.',
        );
      }
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final UserCredential authResult = await _auth.signInWithCredential(
        credential,
      );
      await _seedProfileFromAuthUser(authResult.user);
      await _storage.setRole(selectedRole.value!);
      _continueForSelectedRole();
    } on FirebaseAuthException catch (error) {
      Get.snackbar('Google Sign-In Failed', _googleErrorMessage(error));
    } catch (_) {
      Get.snackbar(
        'Google Sign-In Failed',
        'Please check Firebase Google Sign-In setup and try again.',
      );
    } finally {
      isGoogleLoading.value = false;
    }
  }

  String _googleErrorMessage(FirebaseAuthException error) {
    if (error.code == 'google-token-missing' ||
        error.code == 'invalid-credential' ||
        error.code == 'account-exists-with-different-credential') {
      return 'Google login config missing. For Android package com.app.ar_jobs, add SHA-1/SHA-256 for both debug and release keys in Firebase, enable Google provider in Firebase Auth, then download updated android/app/google-services.json and rebuild.';
    }
    return error.message ?? 'Unable to continue with Google.';
  }

  String _emailErrorMessage(FirebaseAuthException error) {
    if (error.code == 'invalid-email') {
      return 'Please enter a valid email address.';
    }
    if (error.code == 'user-not-found') {
      return 'No account found for this email.';
    }
    if (error.code == 'wrong-password' || error.code == 'invalid-credential') {
      return 'Email or password is incorrect.';
    }
    if (error.code == 'too-many-requests') {
      return 'Too many attempts. Try again later.';
    }
    return error.message ?? 'Unable to login with email.';
  }

  Future<void> _seedProfileFromAuthUser(User? user) async {
    if (user == null || selectedRole.value != UserRole.jobSeeker) {
      return;
    }

    final String resolvedName = (user.displayName ?? '').trim().isNotEmpty
        ? user.displayName!.trim()
        : (user.email ?? '').split('@').first;

    if (_storage.getProfile() == null) {
      final UserProfileModel seeded = UserProfileModel(
        name: resolvedName,
        dob: '',
        location: '',
        profileImagePath: user.photoURL ?? '',
        highestQualification: '',
        degree: '',
        fieldOfStudy: '',
        collegeName: '',
        yearOfPassing: '',
        skills: <String>[],
        isFresher: true,
        experienceCompany: '',
        experienceRole: '',
        experienceYears: '',
        currentCtc: '',
        experienceCertificatePath: '',
        experienceNotes: '',
        resumePath: '',
      );
      await _storage.setProfile(seeded);
    }

    if (Get.isRegistered<JobSeekerController>()) {
      final JobSeekerController jobSeekerController =
          Get.find<JobSeekerController>();
      jobSeekerController.nameController.text = resolvedName;
      jobSeekerController.profileImagePath.value = user.photoURL ?? '';
    }
  }

  void _continueForSelectedRole() {
    if (selectedRole.value == UserRole.employer) {
      if (_storage.getCompanyProfile() == null) {
        Get.offAllNamed(AppRoutes.companySetup);
      } else {
        Get.offAllNamed(AppRoutes.employerShell);
      }
      return;
    }
    if (_storage.getProfile() != null) {
      Get.offAllNamed(AppRoutes.jobSeekerShell);
      return;
    }
    Get.offAllNamed(AppRoutes.profileSetup);
  }

  Future<void> restoreRole() async {
    selectedRole.value = _storage.getRole();
  }

  @override
  void onInit() {
    super.onInit();
    restoreRole();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}
