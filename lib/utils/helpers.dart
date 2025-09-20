import 'package:intl/intl.dart';

class Helpers {
  // Format currency
  static String formatCurrency(double amount) {
    return '₹ ${NumberFormat('#,##,###').format(amount)}';
  }

  // Format date
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  // Format date short
  static String formatDateShort(DateTime date) {
    return DateFormat('MMM dd').format(date);
  }

  // Get month name
  static String getMonthName(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  // Calculate percentage
  static double calculatePercentage(double value, double total) {
    if (total == 0) return 0;
    return (value / total * 100).clamp(0, 100);
  }

  // Get category color index
  static int getCategoryColorIndex(String category, List<String> categories) {
    return categories.indexOf(category) >= 0 
        ? categories.indexOf(category) 
        : category.hashCode.abs();
  }

  // Format percentage
  static String formatPercentage(double percentage) {
    return '${percentage.toInt()}%';
  }

  // Get days remaining
  static int getDaysRemaining(DateTime targetDate) {
    return targetDate.difference(DateTime.now()).inDays;
  }

  // Get greeting based on time
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  // Validate email (if needed for future features)
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Generate random ID
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
