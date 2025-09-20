import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import '../models/expense_model.dart';
import '../models/goal_model.dart';

class HiveService {
  static late Box _userBox;
  static late Box _expenseBox;
  static late Box _goalBox;
  static late Box _appStateBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    
    _userBox = await Hive.openBox('users');
    _expenseBox = await Hive.openBox('expenses');
    _goalBox = await Hive.openBox('goals');
    _appStateBox = await Hive.openBox('app_state');
  }

  // User methods
  static UserModel? getCurrentUser() {
    final userData = _userBox.get('current_user');
    if (userData != null) {
      return UserModel.fromMap(Map<String, dynamic>.from(userData));
    }
    return null;
  }

  static Future<void> saveUser(UserModel user) async {
    await _userBox.put('current_user', user.toMap());
    await _appStateBox.put('profile_complete', true);
  }

  static bool isProfileComplete() {
    return _appStateBox.get('profile_complete', defaultValue: false);
  }

  // Expense methods
  static Future<void> addExpense(ExpenseModel expense) async {
    final expenses = getUserExpenses(expense.userId);
    expenses.add(expense);
    await _expenseBox.put('user_expenses_${expense.userId}', 
        expenses.map((e) => e.toMap()).toList());
  }

  static List<ExpenseModel> getUserExpenses(String userId) {
    final expensesData = _expenseBox.get('user_expenses_$userId', defaultValue: []);
    return (expensesData as List)
        .map((e) => ExpenseModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<void> updateExpense(ExpenseModel expense) async {
    final expenses = getUserExpenses(expense.userId);
    final index = expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      expenses[index] = expense;
      await _expenseBox.put('user_expenses_${expense.userId}', 
          expenses.map((e) => e.toMap()).toList());
    }
  }

  static Future<void> deleteExpense(String expenseId, String userId) async {
    final expenses = getUserExpenses(userId);
    expenses.removeWhere((e) => e.id == expenseId);
    await _expenseBox.put('user_expenses_$userId', 
        expenses.map((e) => e.toMap()).toList());
  }

  // Goal methods
  static Future<void> addGoal(GoalModel goal) async {
    final goals = getUserGoals(goal.userId);
    goals.add(goal);
    await _goalBox.put('user_goals_${goal.userId}', 
        goals.map((g) => g.toMap()).toList());
  }

  static List<GoalModel> getUserGoals(String userId) {
    final goalsData = _goalBox.get('user_goals_$userId', defaultValue: []);
    return (goalsData as List)
        .map((g) => GoalModel.fromMap(Map<String, dynamic>.from(g)))
        .toList();
  }

  static Future<void> updateGoal(GoalModel goal) async {
    final goals = getUserGoals(goal.userId);
    final index = goals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      goals[index] = goal;
      await _goalBox.put('user_goals_${goal.userId}', 
          goals.map((g) => g.toMap()).toList());
    }
  }

  static Future<void> deleteGoal(String goalId, String userId) async {
    final goals = getUserGoals(userId);
    goals.removeWhere((g) => g.id == goalId);
    await _goalBox.put('user_goals_$userId', 
        goals.map((g) => g.toMap()).toList());
  }
}
