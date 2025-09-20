class BudgetModel {
  String id;
  String category;
  double budgetAmount;
  double spentAmount;
  DateTime month;
  String userId;
  DateTime createdDate;
  bool isActive;

  BudgetModel({
    required this.id,
    required this.category,
    required this.budgetAmount,
    this.spentAmount = 0.0,
    required this.month,
    required this.userId,
    required this.createdDate,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'budgetAmount': budgetAmount,
      'spentAmount': spentAmount,
      'month': month.toIso8601String(),
      'userId': userId,
      'createdDate': createdDate.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] ?? '',
      category: map['category'] ?? '',
      budgetAmount: (map['budgetAmount'] ?? 0).toDouble(),
      spentAmount: (map['spentAmount'] ?? 0).toDouble(),
      month: DateTime.parse(map['month'] ?? DateTime.now().toIso8601String()),
      userId: map['userId'] ?? '',
      createdDate: DateTime.parse(map['createdDate'] ?? DateTime.now().toIso8601String()),
      isActive: map['isActive'] ?? true,
    );
  }

  double get remainingAmount => budgetAmount - spentAmount;
  double get progressPercentage => spentAmount / budgetAmount;
  bool get isOverBudget => spentAmount > budgetAmount;
  
  @override
  String toString() {
    return 'BudgetModel(id: $id, category: $category, budgetAmount: $budgetAmount, spentAmount: $spentAmount)';
  }
}
