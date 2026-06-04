import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/job_model.dart';
import '../../../data/models/subscription_plan_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/subscription_controller.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final SubscriptionController controller = Get.find<SubscriptionController>();
  String? selectedId;
  bool _isPurchasing = false;

  @override
  void initState() {
    super.initState();
    selectedId = controller.selectedPlanId.value;
  }

  @override
  Widget build(BuildContext context) {
    final JobModel? targetJob = Get.arguments as JobModel?;

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription Plans')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Choose a plan before applying',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: controller.plans.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, int index) {
                  final SubscriptionPlanModel plan = controller.plans[index];
                  final bool selected = selectedId == plan.id;
                  final bool isPopular = plan.id == 'standard';
                  return _planCard(plan, selected, isPopular);
                },
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F2FF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: const <Widget>[
                  Expanded(
                    child: _BenefitItem(
                      icon: Icons.verified_user_rounded,
                      label: 'Secure\nPayments',
                      color: Color(0xFF7253FF),
                    ),
                  ),
                  Expanded(
                    child: _BenefitItem(
                      icon: Icons.cached_rounded,
                      label: 'Cancel Anytime\nHassle-free',
                      color: Color(0xFF24B760),
                    ),
                  ),
                  Expanded(
                    child: _BenefitItem(
                      icon: Icons.support_agent_rounded,
                      label: '24/7\nSupport',
                      color: Color(0xFF3A7CFF),
                    ),
                  ),
                  Expanded(
                    child: _BenefitItem(
                      icon: Icons.workspace_premium_rounded,
                      label: 'Money Back\nGuarantee',
                      color: Color(0xFFFFA700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _purchaseButton(targetJob),
          ],
        ),
      ),
    );
  }

  Widget _planCard(SubscriptionPlanModel plan, bool selected, bool isPopular) {
    final Color accent = _accentForPlan(plan.id);
    final List<String> badges = _planBenefits(plan);

    return InkWell(
      onTap: () => setState(() => selectedId = plan.id),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent.withValues(alpha: 0.45) : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x0D15224A),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: accent,
              size: 26,
            ),
            const SizedBox(width: 8),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_iconForPlan(plan.id), color: accent, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (isPopular)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7455FF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Most Popular',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${plan.name} Plan',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'INR ${plan.price}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    plan.description,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _planSummary(plan),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: badges
                        .map(
                          (String label) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              label,
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _purchaseButton(JobModel? targetJob) {
    final bool disabled = selectedId == null || _isPurchasing;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: disabled
              ? const LinearGradient(
                  colors: <Color>[Color(0xFFC7CBE3), Color(0xFFA9B0D3)],
                )
              : const LinearGradient(
                  colors: <Color>[Color(0xFF7E4BFF), Color(0xFF3565FF)],
                ),
          boxShadow: disabled
              ? null
              : const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x334357FF),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: disabled
                ? null
                : () async {
                    final SubscriptionPlanModel plan = controller.plans
                        .firstWhere((e) => e.id == selectedId);
                    setState(() => _isPurchasing = true);
                    try {
                      await _showPurchaseLoader();
                      await controller.purchasePlan(plan);
                      await _showPurchaseSuccessDialog(plan.name);
                      if (targetJob == null) {
                        Get.back();
                        return;
                      }
                      Get.offNamed(AppRoutes.applyJob, arguments: targetJob);
                    } finally {
                      if (mounted) {
                        setState(() => _isPurchasing = false);
                      }
                    }
                  },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (_isPurchasing)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                else
                  const Icon(Icons.lock_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  _isPurchasing ? 'Processing...' : 'Purchase Plan',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                if (!_isPurchasing) ...<Widget>[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showPurchaseLoader() async {
    Get.dialog<void>(
      WillPopScope(
        onWillPop: () async => false,
        child: const AlertDialog(
          content: Row(
            children: <Widget>[
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Purchasing your plan...',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
    await Future<void>.delayed(const Duration(seconds: 3));
    if (Get.isDialogOpen == true) {
      Get.back<void>();
    }
  }

  Future<void> _showPurchaseSuccessDialog(String planName) async {
    await Get.dialog<void>(
      AlertDialog(
        title: const Text('Plan Purchased'),
        content: Text('$planName plan purchased successfully.'),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Get.back<void>(),
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  String _planSummary(SubscriptionPlanModel plan) {
    if (plan.id == 'basic') {
      return 'Perfect for getting started with\nessential features.';
    }
    if (plan.id == 'standard') {
      return 'Great for regular users who need\nmore flexibility.';
    }
    return 'Unlimited access for power users\nwho want it all.';
  }

  List<String> _planBenefits(SubscriptionPlanModel plan) {
    if (plan.id == 'basic') {
      return <String>['5 applies', 'Email support'];
    }
    if (plan.id == 'standard') {
      return <String>['20 applies', 'Priority support', 'Advanced filters'];
    }
    return <String>['Unlimited applies', 'Priority support', 'All features'];
  }

  IconData _iconForPlan(String id) {
    if (id == 'basic') return Icons.send_rounded;
    if (id == 'standard') return Icons.shield_rounded;
    return Icons.workspace_premium_rounded;
  }

  Color _accentForPlan(String id) {
    if (id == 'basic') return const Color(0xFF336FFF);
    if (id == 'standard') return const Color(0xFF7455FF);
    return const Color(0xFFFF8A00);
  }
}

class _BenefitItem extends StatelessWidget {
  const _BenefitItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, color: color, size: 21),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
