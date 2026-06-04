import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_routes.dart';
import '../../onboarding/controllers/onboarding_controller.dart';

class OnboardingScreen extends StatelessWidget {
  OnboardingScreen({super.key});

  final OnboardingController controller = Get.find<OnboardingController>();
  final PageController pageController = PageController();

  static const List<Map<String, dynamic>> _items = <Map<String, dynamic>>[
    <String, dynamic>{
      'title': 'Find Jobs That Match Your Skills',
      'subtitle': 'Discover the right opportunities and get hired faster.',
      'icon': Icons.search_rounded,
    },
    <String, dynamic>{
      'title': 'Connect with Top Companies',
      'subtitle': 'Chat, apply and track every application in one app.',
      'icon': Icons.apartment_rounded,
    },
    <String, dynamic>{
      'title': 'One Platform for Employee and Employer',
      'subtitle': 'Inspired by Indeed, LinkedIn and Naukri workflows.',
      'icon': Icons.handshake_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: PageView.builder(
                  controller: pageController,
                  onPageChanged: controller.setPage,
                  itemCount: _items.length,
                  itemBuilder: (_, int index) {
                    final Map<String, dynamic> item = _items[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const SizedBox(height: 24),
                        Text(
                          item['title'] as String,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(item['subtitle'] as String),
                        const Spacer(),
                        Center(
                          child: Container(
                            width: 210,
                            height: 210,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              color: AppColors.primary,
                              size: 96,
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    );
                  },
                ),
              ),
              Obx(
                () => Row(
                  children: List<Widget>.generate(
                    _items.length,
                    (int index) => Container(
                      width: controller.pageIndex.value == index ? 20 : 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: controller.pageIndex.value == index
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  TextButton(
                    onPressed: () => Get.offNamed(AppRoutes.roleSelection),
                    child: const Text('Skip'),
                  ),
                  Obx(
                    () => FilledButton(
                      onPressed: () {
                        if (controller.pageIndex.value == _items.length - 1) {
                          Get.offNamed(AppRoutes.roleSelection);
                          return;
                        }
                        pageController.nextPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeInOut,
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      child: Text(
                        controller.pageIndex.value == _items.length - 1
                            ? 'Start'
                            : 'Next',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
