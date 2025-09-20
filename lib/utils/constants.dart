class AppConstants {
  static const String appName = 'Personal Finance Advisor';
  static const String version = '1.0.0';
  
  // Expense Categories
  static const List<String> expenseCategories = [
    'Food & Dining',
    'Transportation',
    'Shopping',
    'Entertainment',
    'Bills & Utilities',
    'Healthcare',
    'Education',
    'Travel',
  ];
  
  // Goal Categories
  static const List<String> goalCategories = [
    'Emergency Fund',
    'Vacation',
    'Buy a Laptop',
    'Buy a Car',
    'House Down Payment',
    'Custom Goal',
  ];
  
  // Budget Recommendations (as percentage of salary)
  static const Map<String, double> categoryBudgetLimits = {
    'Food & Dining': 0.15,
    'Transportation': 0.12,
    'Shopping': 0.10,
    'Entertainment': 0.08,
    'Bills & Utilities': 0.15,
    'Healthcare': 0.08,
    'Education': 0.10,
    'Travel': 0.10,
  };
  
  // Currency
  static const String currency = '₹';
  static const String currencyName = 'Indian Rupee';
  
  // AI Recommendation Thresholds
  static const double highSpendingThreshold = 0.8; // 80% of salary
  static const double moderateSpendingThreshold = 0.6; // 60% of salary
  static const int minRecommendationAmount = 100; // Minimum amount for recommendations
  
  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 300);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 600);
  static const Duration longAnimationDuration = Duration(milliseconds: 1200);
  
  // Chart Colors
  static const List<String> chartColorHex = [
    '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4',
    '#FECE57', '#FF9FF3', '#54A0FF', '#5F27CD',
  ];
}
