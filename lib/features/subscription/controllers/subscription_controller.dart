import 'dart:async';

import 'package:collection/collection.dart';
import 'package:get/get.dart';

import '../../../data/models/subscription_plan_model.dart';
import '../../../data/services/dummy_data_service.dart';
import '../../../data/services/local_storage_service.dart';

class SubscriptionController extends GetxController {
  final LocalStorageService _storage = LocalStorageService.instance;
  Timer? _planTicker;
  Timer? _employerPlanTicker;
  bool _expiringSeekerPlan = false;
  bool _expiringEmployerPlan = false;

  final List<SubscriptionPlanModel> plans = DummyDataService.plans();
  final List<SubscriptionPlanModel> employerPlans =
      DummyDataService.employerPlans();

  final RxnString selectedPlanId = RxnString();
  final RxInt remainingApplies = 0.obs;
  final Rxn<DateTime> planActivatedAt = Rxn<DateTime>();
  final Rxn<DateTime> planExpiresAt = Rxn<DateTime>();
  final RxString planCountdown = 'No active plan'.obs;

  final RxnString selectedEmployerPlanId = RxnString();
  final RxInt remainingEmployerPosts = 0.obs;
  final Rxn<DateTime> employerPlanActivatedAt = Rxn<DateTime>();
  final Rxn<DateTime> employerPlanExpiresAt = Rxn<DateTime>();
  final RxString employerPlanCountdown = 'No active plan'.obs;

  bool get hasPlan {
    final String? id = selectedPlanId.value;
    final DateTime? expiresAt = planExpiresAt.value;
    if (id == null || id.isEmpty || expiresAt == null) {
      return false;
    }
    return expiresAt.isAfter(DateTime.now());
  }

  bool get canApply =>
      hasPlan && (remainingApplies.value == -1 || remainingApplies.value > 0);

  bool get hasEmployerPlan {
    final String? id = selectedEmployerPlanId.value;
    final DateTime? expiresAt = employerPlanExpiresAt.value;
    if (id == null || id.isEmpty || expiresAt == null) {
      return false;
    }
    return expiresAt.isAfter(DateTime.now());
  }

  bool get canPostJob =>
      hasEmployerPlan &&
      (remainingEmployerPosts.value == -1 || remainingEmployerPosts.value > 0);

  bool get isEmployerPremium => selectedEmployerPlanId.value == 'employer_premium';

  bool get isCompanyVerified => hasEmployerPlan;

  String get planLabel {
    if (!hasPlan) {
      return 'No active plan';
    }
    final SubscriptionPlanModel? plan = selectedPlan;
    if (plan == null) return 'No active plan';
    final String limit = plan.applyLimit == -1
        ? 'Unlimited'
        : '${remainingApplies.value} left';
    return '${plan.name} - $limit';
  }

  String get employerPlanLabel {
    final SubscriptionPlanModel? plan = selectedEmployerPlan;
    if (plan == null) return 'No active employer plan';
    final String limit = plan.applyLimit == -1
        ? 'Unlimited'
        : '${remainingEmployerPosts.value} jobs left';
    return '${plan.name} - $limit';
  }

  String get employerPlanExpiryLabel => employerPlanCountdown.value;
  String get planExpiryLabel => planCountdown.value;

  SubscriptionPlanModel? get selectedPlan {
    final String? id = selectedPlanId.value;
    if (id == null || id.isEmpty) {
      return null;
    }
    return IterableExtension<SubscriptionPlanModel>(
      plans,
    ).firstWhereOrNull((SubscriptionPlanModel e) => e.id == id);
  }

  SubscriptionPlanModel? get selectedEmployerPlan {
    final String? id = selectedEmployerPlanId.value;
    if (id == null || id.isEmpty) {
      return null;
    }
    return IterableExtension<SubscriptionPlanModel>(
      employerPlans,
    ).firstWhereOrNull((SubscriptionPlanModel e) => e.id == id);
  }

  Future<void> initialize() async {
    final String? storedPlanId = _storage.getPlanId();
    selectedPlanId.value =
        (storedPlanId == null || storedPlanId.isEmpty) ? null : storedPlanId;
    remainingApplies.value = _storage.getRemainingApplyCount() ?? 0;
    planActivatedAt.value = _storage.getPlanActivatedAt();
    planExpiresAt.value = _storage.getPlanExpiresAt();

    final String? storedEmployerPlanId = _storage.getEmployerPlanId();
    selectedEmployerPlanId.value =
        (storedEmployerPlanId == null || storedEmployerPlanId.isEmpty)
        ? null
        : storedEmployerPlanId;
    remainingEmployerPosts.value = _storage.getEmployerRemainingPosts() ?? 0;
    employerPlanActivatedAt.value = _storage.getEmployerPlanActivatedAt();
    employerPlanExpiresAt.value = _storage.getEmployerPlanExpiresAt();

    await _validateSeekerPlanState();
    await _validateEmployerPlanState();
    _startPlanTicker();
    _startEmployerPlanTicker();
  }

  Future<void> purchasePlan(SubscriptionPlanModel plan) async {
    final DateTime now = DateTime.now();
    final DateTime expiresAt = now.add(_planDuration(plan.id));

    selectedPlanId.value = plan.id;
    remainingApplies.value = plan.applyLimit;
    planActivatedAt.value = now;
    planExpiresAt.value = expiresAt;

    await _storage.setPlan(plan.id);
    await _storage.setRemainingApplyCount(plan.applyLimit);
    await _storage.setPlanActivation(activatedAt: now, expiresAt: expiresAt);
    _updatePlanCountdown();
  }

  Future<void> purchaseEmployerPlan(SubscriptionPlanModel plan) async {
    final DateTime now = DateTime.now();
    final DateTime expiresAt = now.add(_employerPlanDuration(plan.id));

    selectedEmployerPlanId.value = plan.id;
    remainingEmployerPosts.value = plan.applyLimit;
    employerPlanActivatedAt.value = now;
    employerPlanExpiresAt.value = expiresAt;

    await _storage.setEmployerPlan(plan.id);
    await _storage.setEmployerRemainingPosts(plan.applyLimit);
    await _storage.setEmployerPlanActivation(
      activatedAt: now,
      expiresAt: expiresAt,
    );

    _updateEmployerPlanCountdown();
  }

  Future<void> cancelEmployerPlan() async {
    await _expireEmployerPlan();
  }

  Future<void> consumeApply() async {
    if (remainingApplies.value == -1) {
      return;
    }
    if (remainingApplies.value > 0) {
      remainingApplies.value = remainingApplies.value - 1;
      await _storage.setRemainingApplyCount(remainingApplies.value);
    }
  }

  Future<void> consumeEmployerPost() async {
    if (remainingEmployerPosts.value == -1) {
      return;
    }
    if (remainingEmployerPosts.value > 0) {
      remainingEmployerPosts.value = remainingEmployerPosts.value - 1;
      await _storage.setEmployerRemainingPosts(remainingEmployerPosts.value);
    }
  }

  Duration _employerPlanDuration(String planId) {
    switch (planId) {
      case 'employer_starter':
        return const Duration(days: 30);
      case 'employer_growth':
        return const Duration(days: 90);
      case 'employer_premium':
        return const Duration(days: 365);
      default:
        return const Duration(days: 30);
    }
  }

  Duration _planDuration(String planId) {
    switch (planId) {
      case 'basic':
        return const Duration(days: 30);
      case 'standard':
        return const Duration(days: 90);
      case 'premium':
        return const Duration(days: 365);
      default:
        return const Duration(days: 30);
    }
  }

  void _startPlanTicker() {
    _planTicker?.cancel();
    _updatePlanCountdown();
    _planTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      _updatePlanCountdown();
    });
  }

  void _startEmployerPlanTicker() {
    _employerPlanTicker?.cancel();
    _updateEmployerPlanCountdown();
    _employerPlanTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateEmployerPlanCountdown();
    });
  }

  Future<void> _validateSeekerPlanState() async {
    final String? id = selectedPlanId.value;
    final DateTime? expiresAt = planExpiresAt.value;
    if (id == null || id.isEmpty) {
      return;
    }
    if (expiresAt == null) {
      final DateTime now = DateTime.now();
      final DateTime inferredExpiry = now.add(_planDuration(id));
      planActivatedAt.value = now;
      planExpiresAt.value = inferredExpiry;
      await _storage.setPlanActivation(
        activatedAt: now,
        expiresAt: inferredExpiry,
      );
      return;
    }
    if (expiresAt.isAfter(DateTime.now())) {
      return;
    }
    await _expireSeekerPlan();
  }

  Future<void> _validateEmployerPlanState() async {
    final String? id = selectedEmployerPlanId.value;
    final DateTime? expiresAt = employerPlanExpiresAt.value;
    if (id == null || id.isEmpty || expiresAt == null) {
      return;
    }
    if (expiresAt.isAfter(DateTime.now())) {
      return;
    }
    await _expireEmployerPlan();
  }

  void _updateEmployerPlanCountdown() {
    final String? id = selectedEmployerPlanId.value;
    final DateTime? expiresAt = employerPlanExpiresAt.value;
    if (id == null || id.isEmpty || expiresAt == null) {
      employerPlanCountdown.value = 'No active plan';
      return;
    }

    final Duration remaining = expiresAt.difference(DateTime.now());
    if (remaining.isNegative || remaining.inSeconds <= 0) {
      employerPlanCountdown.value = 'Expired';
      _expireEmployerPlan();
      return;
    }

    final int days = remaining.inDays;
    final int hours = remaining.inHours.remainder(24);
    final int minutes = remaining.inMinutes.remainder(60);
    final int seconds = remaining.inSeconds.remainder(60);

    employerPlanCountdown.value =
        '${days}d ${hours}h ${minutes}m ${seconds}s left';
  }

  void _updatePlanCountdown() {
    final String? id = selectedPlanId.value;
    final DateTime? expiresAt = planExpiresAt.value;
    if (id == null || id.isEmpty || expiresAt == null) {
      planCountdown.value = 'No active plan';
      return;
    }

    final Duration remaining = expiresAt.difference(DateTime.now());
    if (remaining.isNegative || remaining.inSeconds <= 0) {
      planCountdown.value = 'Expired';
      _expireSeekerPlan();
      return;
    }

    final int days = remaining.inDays;
    final int hours = remaining.inHours.remainder(24);
    final int minutes = remaining.inMinutes.remainder(60);
    final int seconds = remaining.inSeconds.remainder(60);

    planCountdown.value = '${days}d ${hours}h ${minutes}m ${seconds}s left';
  }

  Future<void> _expireSeekerPlan() async {
    if (_expiringSeekerPlan) {
      return;
    }
    _expiringSeekerPlan = true;
    try {
      selectedPlanId.value = null;
      remainingApplies.value = 0;
      planActivatedAt.value = null;
      planExpiresAt.value = null;

      await _storage.setPlan('');
      await _storage.setRemainingApplyCount(0);
      await _storage.clearPlanActivation();

      planCountdown.value = 'No active plan';
    } finally {
      _expiringSeekerPlan = false;
    }
  }

  Future<void> _expireEmployerPlan() async {
    if (_expiringEmployerPlan) {
      return;
    }
    _expiringEmployerPlan = true;
    try {
      selectedEmployerPlanId.value = null;
      remainingEmployerPosts.value = 0;
      employerPlanActivatedAt.value = null;
      employerPlanExpiresAt.value = null;

      await _storage.setEmployerPlan('');
      await _storage.setEmployerRemainingPosts(0);
      await _storage.clearEmployerPlanActivation();

      employerPlanCountdown.value = 'No active plan';
    } finally {
      _expiringEmployerPlan = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  @override
  void onClose() {
    _planTicker?.cancel();
    _employerPlanTicker?.cancel();
    super.onClose();
  }
}
