import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../routes/app_routes.dart';
import 'auth_controller.dart';

class RoleSelectionController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  Rxn<UserRole> get selectedRole => _authController.selectedRole;

  void selectRole(UserRole role) {
    _authController.setRole(role);
  }

  void onContinue() {
    if (selectedRole.value == null) {
      Get.snackbar('Select Role', 'Please choose Job Seeker or Employer');
      return;
    }
    Get.toNamed(AppRoutes.login);
  }
}
