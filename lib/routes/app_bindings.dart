import 'package:get/get.dart';

import '../features/auth/controllers/auth_controller.dart';
import '../features/auth/controllers/role_selection_controller.dart';
import '../features/employer/controllers/company_controller.dart';
import '../features/employer/controllers/employer_controller.dart';
import '../features/employer/controllers/job_controller.dart';
import '../features/job_seeker/controllers/edit_profile_controller.dart';
import '../features/job_seeker/controllers/job_seeker_controller.dart';
import '../features/onboarding/controllers/onboarding_controller.dart';
import '../features/subscription/controllers/subscription_controller.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<OnboardingController>(OnboardingController(), permanent: true);
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<RoleSelectionController>(RoleSelectionController(), permanent: true);
    Get.put<SubscriptionController>(SubscriptionController(), permanent: true);
    Get.put<JobSeekerController>(JobSeekerController(), permanent: true);
    Get.put<EditProfileController>(EditProfileController(), permanent: true);
    Get.put<CompanyController>(CompanyController(), permanent: true);
    Get.put<JobController>(JobController(), permanent: true);
    Get.put<EmployerController>(EmployerController(), permanent: true);
  }
}
