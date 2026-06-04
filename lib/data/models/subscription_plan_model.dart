class SubscriptionPlanModel {
  SubscriptionPlanModel({
    required this.id,
    required this.name,
    required this.price,
    required this.applyLimit,
    required this.description,
  });

  final String id;
  final String name;
  final int price;
  final int applyLimit; // -1 means unlimited
  final String description;
}
