import 'expense_model.dart';

class UserModel {
  String id;
  String username;
  double monthlySalary;
  double expectedSavingsPerMonth;
  String? profilePicturePath;
  DateTime createdDate;
  DateTime lastUpdated;
  bool isProfileComplete;

  UserModel({
    required this.id,
    required this.username,
    required this.monthlySalary,
    required this.expectedSavingsPerMonth,
    this.profilePicturePath,
    required this.createdDate,
    required this.lastUpdated,
    this.isProfileComplete = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'monthlySalary': monthlySalary,
      'expectedSavingsPerMonth': expectedSavingsPerMonth,
      'profilePicturePath': profilePicturePath,
      'createdDate': createdDate.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
      'isProfileComplete': isProfileComplete,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      username: map['username'] ?? '',
      monthlySalary: (map['monthlySalary'] ?? 0).toDouble(),
      expectedSavingsPerMonth: (map['expectedSavingsPerMonth'] ?? 0).toDouble(),
      profilePicturePath: map['profilePicturePath'],
      createdDate: DateTime.parse(map['createdDate'] ?? DateTime.now().toIso8601String()),
      lastUpdated: DateTime.parse(map['lastUpdated'] ?? DateTime.now().toIso8601String()),
      isProfileComplete: map['isProfileComplete'] ?? false,
    );
  }

  double getCurrentBalance(List<ExpenseModel> expenses) {
    final thisMonth = DateTime.now();
    final monthlyExpenses = expenses
        .where((expense) => 
            expense.date.month == thisMonth.month && 
            expense.date.year == thisMonth.year)
        .fold<double>(0.0, (sum, expense) => sum + expense.amount);
    
    return monthlySalary - monthlyExpenses;
  }

  double getTotalSpentThisMonth(List<ExpenseModel> expenses) {
    final thisMonth = DateTime.now();
    return expenses
        .where((expense) => 
            expense.date.month == thisMonth.month && 
            expense.date.year == thisMonth.year)
        .fold<double>(0.0, (sum, expense) => sum + expense.amount);
  }

  Map<String, double> getCategoryWiseSpending(List<ExpenseModel> expenses) {
    final thisMonth = DateTime.now();
    final categoryTotals = <String, double>{};
    
    for (final expense in expenses) {
      if (expense.date.month == thisMonth.month && 
          expense.date.year == thisMonth.year) {
        categoryTotals[expense.category] = 
            (categoryTotals[expense.category] ?? 0) + expense.amount;
      }
    }
    
    return categoryTotals;
  }
}
