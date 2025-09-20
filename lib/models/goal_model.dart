class GoalModel {
  String id;
  String title;
  double targetAmount;
  double savedAmount;
  DateTime targetDate;
  String? description;
  String category;
  DateTime createdDate;
  String userId;
  bool isCompleted;

  GoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0.0,
    required this.targetDate,
    this.description,
    required this.category,
    required this.createdDate,
    required this.userId,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'targetAmount': targetAmount,
      'savedAmount': savedAmount,
      'targetDate': targetDate.toIso8601String(),
      'description': description,
      'category': category,
      'createdDate': createdDate.toIso8601String(),
      'userId': userId,
      'isCompleted': isCompleted,
    };
  }

  factory GoalModel.fromMap(Map<String, dynamic> map) {
    return GoalModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      targetAmount: (map['targetAmount'] ?? 0).toDouble(),
      savedAmount: (map['savedAmount'] ?? 0).toDouble(),
      targetDate: DateTime.parse(map['targetDate'] ?? DateTime.now().toIso8601String()),
      description: map['description'],
      category: map['category'] ?? '',
      createdDate: DateTime.parse(map['createdDate'] ?? DateTime.now().toIso8601String()),
      userId: map['userId'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  double get remainingAmount => targetAmount - savedAmount;
  double get progressPercentage => savedAmount / targetAmount;
  int get daysRemaining => targetDate.difference(DateTime.now()).inDays;
}
