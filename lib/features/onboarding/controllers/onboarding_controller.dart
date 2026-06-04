import 'package:get/get.dart';

class OnboardingController extends GetxController {
  final RxInt pageIndex = 0.obs;

  void setPage(int index) => pageIndex.value = index;
}
