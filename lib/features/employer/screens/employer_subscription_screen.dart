import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/subscription_plan_model.dart';
import '../../../widgets/info_card.dart';
import '../../../widgets/primary_button.dart';
import '../../subscription/controllers/subscription_controller.dart';
import 'employer_plan_activation_success_screen.dart';

class EmployerSubscriptionScreen extends StatefulWidget {
  const EmployerSubscriptionScreen({super.key});

  @override
  State<EmployerSubscriptionScreen> createState() =>
      _EmployerSubscriptionScreenState();
}

class _EmployerSubscriptionScreenState extends State<EmployerSubscriptionScreen> {
  final SubscriptionController controller = Get.find<SubscriptionController>();
  String? selectedId;

  @override
  void initState() {
    super.initState();
    selectedId = controller.selectedEmployerPlanId.value;
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> args =
        (Get.arguments as Map<String, dynamic>?) ?? <String, dynamic>{};
    final bool redirectToPostJob = args['redirectToPostJob'] == true;

    return Scaffold(
      appBar: AppBar(title: const Text('Employer Subscription')),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Obx(
              () => InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      controller.hasEmployerPlan
                          ? 'Current: ${controller.employerPlanLabel}'
                          : 'Choose a plan to post jobs',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.hasEmployerPlan
                          ? 'Ends in ${controller.employerPlanExpiryLabel}'
                          : 'No active plan',
                    ),
                    if (controller.hasEmployerPlan) ...<Widget>[
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: _startCancelPlanFlow,
                          icon: const Icon(Icons.cancel_outlined, size: 16),
                          label: const Text('Cancel Current Plan'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: controller.employerPlans.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, int index) {
                  final SubscriptionPlanModel plan =
                      controller.employerPlans[index];
                  final bool selected = selectedId == plan.id;
                  return InkWell(
                    onTap: () => setState(() => selectedId = plan.id),
                    child: InfoCard(
                      child: Row(
                        children: <Widget>[
                          Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  plan.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(plan.description),
                              ],
                            ),
                          ),
                          Text(
                            'INR ${plan.price}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            PrimaryButton(
              text: 'Activate Plan',
              onPressed: selectedId == null
                  ? null
                  : () async {
                      final SubscriptionPlanModel plan = controller.employerPlans
                          .firstWhere(
                            (SubscriptionPlanModel e) => e.id == selectedId,
                          );
                      await _showLoader('Activating your plan...');
                      await controller.purchaseEmployerPlan(plan);
                      await Get.to<bool>(
                        () => EmployerPlanActivationSuccessScreen(
                          plan: plan,
                          expiryLabel: controller.employerPlanExpiryLabel,
                          remainingPosts: controller.remainingEmployerPosts.value,
                        ),
                      );
                      if (redirectToPostJob) {
                        Get.back(result: true);
                        return;
                      }
                      Get.back();
                    },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLoader(String message) async {
    Get.dialog<void>(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          content: Row(
            children: <Widget>[
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }

  Future<void> _startCancelPlanFlow() async {
    await _showLoader('Preparing cancellation questions...');
    String reason = 'I am not posting enough jobs';
    String suggestion = 'Lower pricing';
    bool mightReturn = true;

    await Get.bottomSheet<void>(
      StatefulBuilder(
        builder: (BuildContext context, void Function(void Function()) setModal) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text(
                      'Before you cancel',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    const Text('What is the main reason for cancellation?'),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: reason,
                      items: const <DropdownMenuItem<String>>[
                        DropdownMenuItem(
                          value: 'I am not posting enough jobs',
                          child: Text('I am not posting enough jobs'),
                        ),
                        DropdownMenuItem(
                          value: 'Plan is expensive',
                          child: Text('Plan is expensive'),
                        ),
                        DropdownMenuItem(
                          value: 'I did not find quality applicants',
                          child: Text('I did not find quality applicants'),
                        ),
                        DropdownMenuItem(
                          value: 'I only needed this for a short time',
                          child: Text('I only needed this for a short time'),
                        ),
                      ],
                      onChanged: (String? value) {
                        if (value == null) {
                          return;
                        }
                        setModal(() => reason = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text('What can we improve for you?'),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: suggestion,
                      items: const <DropdownMenuItem<String>>[
                        DropdownMenuItem(
                          value: 'Lower pricing',
                          child: Text('Lower pricing'),
                        ),
                        DropdownMenuItem(
                          value: 'Better candidate quality',
                          child: Text('Better candidate quality'),
                        ),
                        DropdownMenuItem(
                          value: 'More visibility for job posts',
                          child: Text('More visibility for job posts'),
                        ),
                        DropdownMenuItem(
                          value: 'Dedicated support',
                          child: Text('Dedicated support'),
                        ),
                      ],
                      onChanged: (String? value) {
                        if (value == null) {
                          return;
                        }
                        setModal(() => suggestion = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('I may come back later'),
                      value: mightReturn,
                      onChanged: (bool value) {
                        setModal(() => mightReturn = value);
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Get.back(),
                            child: const Text('Keep Plan'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () async {
                              Get.back();
                              await _showLoader('Cancelling your plan...');
                              await controller.cancelEmployerPlan();
                              Get.snackbar(
                                'Plan Cancelled',
                                'Reason: $reason\nImprove: $suggestion${mightReturn ? '\nWe will remind you later.' : ''}',
                                snackPosition: SnackPosition.BOTTOM,
                                duration: const Duration(seconds: 4),
                              );
                            },
                            child: const Text('Confirm Cancel'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }
}
