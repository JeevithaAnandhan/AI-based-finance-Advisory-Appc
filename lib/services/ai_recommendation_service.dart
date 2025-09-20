import '../models/user_model.dart';
import '../models/expense_model.dart';
import '../models/goal_model.dart';

class AIRecommendationService {
  static List<String> getSmartRecommendations(UserModel user, List<ExpenseModel> expenses, List<GoalModel> goals) {
    final recommendations = <String>[];
    final spending = user.getCategoryWiseSpending(expenses);
    final totalSpent = user.getTotalSpentThisMonth(expenses);
    final salary = user.monthlySalary;
    final expectedSavings = user.expectedSavingsPerMonth;
    
    // Overall spending analysis
    if (totalSpent > salary * 0.9) {
      recommendations.add("🚨 You're spending 90% of your salary! Consider reducing expenses to meet your savings goal.");
    } else if (totalSpent > salary * 0.8) {
      recommendations.add("⚠️ You're spending 80% of your salary. You're on track but could save more!");
    } else if (totalSpent < salary * 0.5) {
      recommendations.add("✅ Excellent! You're spending only ${((totalSpent/salary)*100).toInt()}% of your salary. Great financial discipline!");
    } else {
      recommendations.add("✅ Good job! You're maintaining reasonable spending discipline.");
    }
    
    // Category-wise recommendations
    for (final entry in spending.entries) {
      final category = entry.key;
      final amount = entry.value;
      final percentage = (amount / salary) * 100;
      
      if (category == 'Food & Dining' && percentage > 15) {
        recommendations.add("🍽️ You're spending ${percentage.toInt()}% on dining! Try cooking at home to save ₹${(amount * 0.3).toInt()} monthly.");
      }
      
      if (category == 'Entertainment' && percentage > 10) {
        recommendations.add("🎬 Entertainment expenses are high at ${percentage.toInt()}%. Consider free activities to save ₹${(amount * 0.5).toInt()}.");
      }
      
      if (category == 'Shopping' && percentage > 20) {
        recommendations.add("🛍️ Shopping is ${percentage.toInt()}% of your income! Create a wishlist and wait 24hrs before buying.");
      }
      
      if (category == 'Transportation' && percentage > 15) {
        recommendations.add("🚗 Transport costs are high. Consider carpooling or public transport to save money.");
      }
    }
    
    // Goal-based recommendations
    for (final goal in goals.where((g) => !g.isCompleted)) {
      final monthsRemaining = goal.daysRemaining / 30;
      if (monthsRemaining > 0) {
        final requiredMonthlySaving = goal.remainingAmount / monthsRemaining;
        
        if (requiredMonthlySaving > expectedSavings) {
          recommendations.add("🎯 To achieve '${goal.title}', you need to save ₹${requiredMonthlySaving.toInt()}/month. Current plan: ₹${expectedSavings.toInt()}/month.");
        } else {
          recommendations.add("🏆 You're on track for '${goal.title}'! Keep up the great work!");
        }
      }
    }
    
    // Smart saving tips
    final actualSavings = salary - totalSpent;
    if (actualSavings < expectedSavings) {
      final deficit = expectedSavings - actualSavings;
      recommendations.add("💡 You're ₹${deficit.toInt()} short of your savings goal. Try the 50-30-20 rule: 50% needs, 30% wants, 20% savings.");
    }
    
    // Achievement recognition
    if (actualSavings >= expectedSavings * 1.2) {
      recommendations.add("🎉 Amazing! You're saving 20% more than planned. Consider increasing your savings goal!");
    }
    
    return recommendations.take(5).toList();
  }
  
  static List<String> getGoalAchievementTips(GoalModel goal) {
    final tips = <String>[];
    final monthsRemaining = goal.daysRemaining / 30;
    final requiredMonthlySaving = goal.remainingAmount / monthsRemaining.clamp(1, double.infinity);
    
    tips.add("📅 ${monthsRemaining.toInt()} months left for '${goal.title}'");
    tips.add("💰 Save ₹${requiredMonthlySaving.toInt()} monthly to achieve this goal");
    
    // Specific tips based on goal type
    switch (goal.category) {
      case 'Emergency Fund':
        tips.add("🛡️ Automate transfers to a separate savings account");
        tips.add("💡 Aim for 6 months of expenses for complete security");
        break;
      case 'Vacation':
        tips.add("✈️ Book in advance for better deals");
        tips.add("🏠 Consider off-season travel to save 30-40%");
        break;
      case 'Buy a Laptop':
        tips.add("💻 Wait for sale seasons (festive/year-end) for 20% savings");
        tips.add("🔍 Compare prices across platforms before buying");
        break;
      case 'Buy a Car':
        tips.add("🚗 Consider certified pre-owned vehicles for better value");
        tips.add("💸 Factor in insurance, maintenance, and fuel costs");
        break;
      case 'House Down Payment':
        tips.add("🏠 Research government schemes for first-time buyers");
        tips.add("📊 Aim for 20% down payment to avoid PMI");
        break;
      default:
        tips.add("🎯 Break your goal into smaller monthly targets");
        tips.add("📈 Track progress weekly to stay motivated");
        break;
    }
    
    return tips;
  }

  static String getCategoryAdvice(String category, double spent, double salary) {
    final percentage = (spent / salary) * 100;
    
    switch (category) {
      case 'Food & Dining':
        if (percentage > 20) return "🍽️ Food spending is very high! Try meal planning and cooking at home.";
        if (percentage > 15) return "🥗 Consider reducing dining out frequency to save money.";
        return "🍳 Good control on food expenses!";
      
      case 'Transportation':
        if (percentage > 15) return "🚗 Transportation costs are high. Consider carpooling or public transport.";
        if (percentage > 10) return "🚇 Look for more economical commute options.";
        return "🚌 Good job managing transport costs!";
      
      case 'Shopping':
        if (percentage > 25) return "🛍️ Shopping expenses are very high! Implement a 24-hour wait rule.";
        if (percentage > 15) return "💳 Try to distinguish between needs and wants before purchasing.";
        return "🛒 Reasonable shopping habits!";
      
      case 'Entertainment':
        if (percentage > 15) return "🎬 Entertainment spending is high. Look for free activities and events.";
        if (percentage > 10) return "🎮 Consider cheaper entertainment alternatives.";
        return "🎭 Good balance of entertainment spending!";
      
      default:
        if (percentage > 20) return "⚠️ High spending in this category. Review if all expenses are necessary.";
        if (percentage > 10) return "📊 Monitor this category to avoid overspending.";
        return "✅ Spending in this category looks reasonable.";
    }
  }
}
