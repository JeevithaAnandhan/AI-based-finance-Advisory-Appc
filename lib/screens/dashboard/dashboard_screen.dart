import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../widgets/gradient_container.dart';
import '../../models/user_model.dart';
import '../../models/expense_model.dart';
import '../../models/goal_model.dart';
import '../../services/hive_service.dart';
import '../../services/ai_recommendation_service.dart';
import '../expenses/add_expense_screen.dart';
import '../analytics/analytics_screen.dart';
import '../budgets/budgets_goals_screen.dart';


const COLOR_PRIMARY = Color(0xFF6C63FF);
const COLOR_SECONDARY = Color(0xFF4ECDC4);
const COLOR_ACCENT = Color(0xFFFF6B9D);
const COLOR_BACKGROUND = Color(0xFF0F0F23);
const COLOR_CARD_BACKGROUND = Color(0xFF1A1A2E);
const COLOR_TEXT_PRIMARY = Color(0xFFFFFFFF);
const COLOR_TEXT_SECONDARY = Color(0xFFB0B3B8);
const COLOR_TEXT_TERTIARY = Color(0xFF65676B);
const COLOR_ERROR = Color(0xFFF44336);
const COLOR_SUCCESS = Color(0xFF4CAF50);

final GRADIENT_PRIMARY = LinearGradient(
  colors: [Color(0xFF6C63FF), Color(0xFF5A52FF)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

final GRADIENT_CARD = LinearGradient(
  colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

final CATEGORY_COLORS = [
  Color(0xFFFF6B6B),
  Color(0xFF4ECDC4),
  Color(0xFF45B7D1),
  Color(0xFF96CEB4),
  Color(0xFFFECE57),
  Color(0xFFFF9FF3),
  Color(0xFF54A1FF),
  Color(0xFF5F27CD),
];

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _fabController;
  late List<Animation<double>> _cardAnimations;
  //late Animation<double> _fabAnimation;

  int _selectedIndex = 0;
  UserModel? _currentUser;
  List<ExpenseModel> _expenses = [];
  List<GoalModel> _goals = [];
  List<String> _recommendations = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _initAnimations();
  }

  void _loadUserData() {
    _currentUser = HiveService.getCurrentUser();
    if (_currentUser != null) {
      _expenses = HiveService.getUserExpenses(_currentUser!.id);
      _goals = HiveService.getUserGoals(_currentUser!.id);
      _recommendations = AIRecommendationService.getSmartRecommendations(_currentUser!, _expenses, _goals);
    }
  }

  void _initAnimations() {
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: 1200));
    _fabController = AnimationController(vsync: this, duration: Duration(milliseconds: 800));
    _cardAnimations = List.generate(6, (index) =>
        Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
                parent: _controller,
                curve: Interval(index * 0.1, index * 0.1 + 0.6, curve: Curves.easeOutBack))));
    //_fabAnimation = Tween<double>(begin: 0.0, end: 1.0)
       // .animate(CurvedAnimation(parent: _fabController, curve: Curves.elasticOut));
    _controller.forward();
    Future.delayed(Duration(milliseconds: 800), () => _fabController.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [COLOR_PRIMARY.withOpacity(0.1), COLOR_BACKGROUND, COLOR_BACKGROUND],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _selectedIndex == 0 ? _buildDashboard() : _buildOtherScreens(),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: _selectedIndex == 0 ? _buildFloatingActionButton() : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildDashboard() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          _loadUserData();
          setState(() {});
        },
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(),
            SliverPadding(
              padding: EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildWelcomeCard(),
                  SizedBox(height: 20),
                  _buildFinancialSummary(),
                  SizedBox(height: 20),
                  _buildSpendingChart(),
                  SizedBox(height: 20),
                  _buildAIRecommendations(),
                  SizedBox(height: 20),
                  _buildQuickActions(),
                  SizedBox(height: 20),
                  _buildRecentTransactions(),
                  SizedBox(height: 100),
                ]),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    final greeting = _getGreeting();
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: COLOR_PRIMARY,
            child: Text(
              _currentUser?.username.substring(0, 1).toUpperCase() ?? 'U',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(greeting, style: TextStyle(fontSize: 12, color: COLOR_TEXT_SECONDARY, fontWeight: FontWeight.w400)),
                Text(_currentUser?.username ?? 'User', style: TextStyle(fontSize: 18, color: COLOR_TEXT_PRIMARY, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          IconButton(icon: Icon(Icons.notifications_outlined, color: COLOR_TEXT_SECONDARY), onPressed: () {}),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _buildWelcomeCard() {
    final totalSpent = _currentUser?.getTotalSpentThisMonth(_expenses) ?? 0;
    final balance = _currentUser?.getCurrentBalance(_expenses) ?? 0;
    final salary = _currentUser?.monthlySalary ?? 0;
    final spendingPercent = salary > 0 ? (totalSpent / salary) * 100 : 0;

    return AnimatedBuilder(
      animation: _cardAnimations[0],
      builder: (context, child) => Transform.scale(
        scale: _cardAnimations[0].value,
        child: Opacity(
          opacity: _cardAnimations[0].value,
          child: GradientContainer(
            gradient: GRADIENT_PRIMARY,
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Current Balance', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16, fontWeight: FontWeight.w500)),
                    SizedBox(height: 8),
                    Text('₹ ${balance.toStringAsFixed(0)}', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                    Text('From ₹ ${salary.toStringAsFixed(0)} salary', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
                  ]),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(16)),
                    child: Icon(balance >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: Colors.white, size: 32),
                  ),
                ]),
                SizedBox(height: 20),
                LinearProgressIndicator(value: spendingPercent / 100, backgroundColor: Colors.white.withOpacity(0.3), valueColor: AlwaysStoppedAnimation<Color>(spendingPercent > 80 ? Colors.red : Colors.white)),
                SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Spending Progress', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12)),
                  Text('${spendingPercent.toInt()}% of salary', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                ])
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFinancialSummary() {
    final totalSpent = _currentUser?.getTotalSpentThisMonth(_expenses) ?? 0;
    final expectedSavings = _currentUser?.expectedSavingsPerMonth ?? 0;

    return AnimatedBuilder(
      animation: _cardAnimations[1],
      builder: (context, child) => Transform.scale(
        scale: _cardAnimations[1].value,
        child: Opacity(
          opacity: _cardAnimations[1].value,
          child: Row(
            children: [
              Expanded(child: _buildSummaryCard('Spent This Month', '₹ ${totalSpent.toStringAsFixed(0)}', Icons.arrow_upward_rounded, COLOR_ERROR)),
              SizedBox(width: 12),
              Expanded(child: _buildSummaryCard('Expected Savings', '₹ ${expectedSavings.toStringAsFixed(0)}', Icons.savings, COLOR_SUCCESS)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String amount, IconData icon, Color color) {
    return GradientContainer(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: color, size: 24),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.trending_up, color: color, size: 16),
            ),
          ]),
          SizedBox(height: 16),
          Text(title, style: TextStyle(color: COLOR_TEXT_SECONDARY, fontSize: 12)),
          SizedBox(height: 4),
          Text(amount, style: TextStyle(color: COLOR_TEXT_PRIMARY, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSpendingChart() {
    if (_currentUser == null) return SizedBox();
    final categorySpending = _currentUser!.getCategoryWiseSpending(_expenses);
    if (categorySpending.isEmpty) return _buildEmptyChart();

    return AnimatedBuilder(
      animation: _cardAnimations[2],
      builder: (context, child) => Transform.scale(
        scale: _cardAnimations[2].value,
        child: Opacity(
          opacity: _cardAnimations[2].value,
          child: GradientContainer(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Category Spending', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: COLOR_TEXT_PRIMARY)),
                SizedBox(height: 20),
                Container(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 50,
                      sections: _getPieChartSections(categorySpending),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                _buildLegend(categorySpending)
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _getPieChartSections(Map<String, double> spending) {
    final total = spending.values.fold(0.0, (sum, item) => sum + item);
    final colors = CATEGORY_COLORS;

    return spending.entries.map((entry) {
      final idx = spending.keys.toList().indexOf(entry.key);
      final percentage = (entry.value / total) * 100;

      return PieChartSectionData(
        color: colors[idx % colors.length],
        value: entry.value,
        title: '${percentage.toInt()}%',
        radius: 70,
        titleStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      );
    }).toList();
  }

  Widget _buildLegend(Map<String, double> spending) {
    final colors = CATEGORY_COLORS;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: spending.entries.map((entry) {
        final idx = spending.keys.toList().indexOf(entry.key);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: colors[idx % colors.length], shape: BoxShape.circle),
            ),
            SizedBox(width: 4),
            Text('${entry.key}: ₹${entry.value.toInt()}', style: TextStyle(fontSize: 12, color: COLOR_TEXT_SECONDARY)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildEmptyChart() {
    return AnimatedBuilder(
      animation: _cardAnimations[2],
      builder: (context, child) => Transform.scale(
        scale: _cardAnimations[2].value,
        child: Opacity(
          opacity: _cardAnimations[2].value,
          child: GradientContainer(
            padding: EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(Icons.pie_chart_outline_rounded, size: 60, color: COLOR_TEXT_SECONDARY),
                SizedBox(height: 16),
                Text("No Spending Data", style: TextStyle(color: COLOR_TEXT_SECONDARY, fontWeight: FontWeight.w600, fontSize: 18)),
                SizedBox(height: 8),
                Text("Add expenses to see spending breakdown", textAlign: TextAlign.center, style: TextStyle(color: COLOR_TEXT_TERTIARY, fontSize: 14)),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    final result = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddExpenseScreen()));
                    if (result == true) setState(() => _loadUserData());
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: COLOR_PRIMARY, foregroundColor: Colors.white),
                  child: Text("Add Expense"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAIRecommendations() {
    if (_recommendations.isEmpty) return SizedBox();

    return AnimatedBuilder(
      animation: _cardAnimations[3],
      builder: (context, child) => Transform.scale(
        scale: _cardAnimations[3].value,
        child: Opacity(
          opacity: _cardAnimations[3].value,
          child: GradientContainer(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.psychology_rounded, color: COLOR_ACCENT, size: 24),
                  SizedBox(width: 12),
                  Text("AI Recommendations", style: TextStyle(color: COLOR_TEXT_PRIMARY, fontSize: 20, fontWeight: FontWeight.bold)),
                ]),
                SizedBox(height: 16),
                ..._recommendations.take(3).map((rec) => Container(
                  margin: EdgeInsets.only(bottom: 12),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: COLOR_ACCENT.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: COLOR_ACCENT.withOpacity(0.3), width: 1),
                  ),
                  child: Text(rec, style: TextStyle(color: COLOR_TEXT_PRIMARY, fontSize: 14, height: 1.4)),
                )),
                if (_recommendations.length > 3)
                  TextButton(
                    onPressed: _showAllRecommendations,
                    child: Text("View All Recommendations", style: TextStyle(color: COLOR_ACCENT)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAllRecommendations() {
    showModalBottomSheet(
      context: context,
      backgroundColor: COLOR_CARD_BACKGROUND,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("All AI Recommendations", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: COLOR_TEXT_PRIMARY)),
            SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _recommendations.length,
                itemBuilder: (context, index) => Container(
                  margin: EdgeInsets.only(bottom: 12),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(color: COLOR_ACCENT.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Text(_recommendations[index], style: TextStyle(color: COLOR_TEXT_PRIMARY, fontSize: 14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return AnimatedBuilder(
      animation: _cardAnimations[4],
      builder: (context, child) => Transform.scale(
        scale: _cardAnimations[4].value,
        child: Opacity(
          opacity: _cardAnimations[4].value,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Quick Actions", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: COLOR_TEXT_PRIMARY)),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildQuickActionCard("View Analytics", "Detailed insights", Icons.analytics_rounded, COLOR_PRIMARY, () => setState(() => _selectedIndex = 2))),
                  SizedBox(width: 12),
                  Expanded(child: _buildQuickActionCard("Manage Goals", "Track progress", Icons.flag_rounded, COLOR_SECONDARY, () => setState(() => _selectedIndex = 3))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: GradientContainer(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(height: 16),
            Text(title, style: TextStyle(color: COLOR_TEXT_PRIMARY, fontWeight: FontWeight.w600, fontSize: 16)),
            SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: COLOR_TEXT_SECONDARY, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactions() {
    final recentExpenses = _expenses.take(3).toList();

    return AnimatedBuilder(
      animation: _cardAnimations[5],
      builder: (context, child) => Transform.scale(
        scale: _cardAnimations[5].value,
        child: Opacity(
          opacity: _cardAnimations[5].value,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text("Recent Transactions", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: COLOR_TEXT_PRIMARY)),
                TextButton(
                    onPressed: () => setState(() => _selectedIndex = 2),
                    child: Text("View All", style: TextStyle(color: COLOR_PRIMARY))),
              ]),
              SizedBox(height: 16),
              recentExpenses.isEmpty
                  ? GradientContainer(
                      padding: EdgeInsets.all(32),
                      child: Column(children: [
                        Icon(Icons.receipt_long_outlined, size: 48, color: COLOR_TEXT_SECONDARY),
                        SizedBox(height: 16),
                        Text("No transactions yet", style: TextStyle(color: COLOR_TEXT_SECONDARY, fontSize: 16)),
                        SizedBox(height: 8),
                        Text("Add your first expense to get started", style: TextStyle(color: COLOR_TEXT_TERTIARY, fontSize: 14))
                      ]),
                    )
                  : Column(
                      children: recentExpenses.map(_buildTransactionItem).toList(),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionItem(ExpenseModel expense) {
    final categoryColor = CATEGORY_COLORS[expense.category.hashCode % CATEGORY_COLORS.length];
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: GradientContainer(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: categoryColor.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
              child: Icon(_getCategoryIcon(expense.category), color: categoryColor, size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(expense.title, style: TextStyle(color: COLOR_TEXT_PRIMARY, fontSize: 16, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                SizedBox(height: 4),
                Text("${expense.category} • ${expense.date.day}/${expense.date.month}", style: TextStyle(color: COLOR_TEXT_SECONDARY, fontSize: 12)),
              ]),
            ),
            Text("₹${expense.amount.toStringAsFixed(0)}", style: TextStyle(color: COLOR_ERROR, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food & Dining':
        return Icons.restaurant_rounded;
      case 'Transportation':
        return Icons.directions_car_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Entertainment':
        return Icons.movie_rounded;
      case 'Bills & Utilities':
        return Icons.receipt_rounded;
      case 'Healthcare':
        return Icons.local_hospital_rounded;
      case 'Education':
        return Icons.school_rounded;
      case 'Travel':
        return Icons.flight_rounded;
      default:
        return Icons.category_rounded;
    }
  }
  Widget _buildOtherScreens() {
  switch (_selectedIndex) {
    case 1:
      return AddExpenseScreen();
    case 2:
      return AnalyticsScreen();
    case 3:
      return BudgetsGoalsScreen();
    default:
      return _buildDashboard();
  }
}

Widget _buildBottomNavigationBar() {
  return BottomNavigationBar(
    currentIndex: _selectedIndex,
    onTap: (index) => setState(() => _selectedIndex = index),
    selectedItemColor: COLOR_PRIMARY,
    unselectedItemColor: COLOR_TEXT_SECONDARY,
    type: BottomNavigationBarType.fixed,
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: "Dashboard"),
      BottomNavigationBarItem(icon: Icon(Icons.add), label: "Add Expense"),
      BottomNavigationBarItem(icon: Icon(Icons.analytics), label: "Analytics"),
      BottomNavigationBarItem(icon: Icon(Icons.flag), label: "Goals"),
    ],
  );
}

Widget _buildFloatingActionButton() {
  return FloatingActionButton(
    onPressed: () async {
      bool? inserted = await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => AddExpenseScreen()),
      );
      if (inserted == true) setState(() => _loadUserData());
    },
    backgroundColor: COLOR_PRIMARY,
    child: Icon(Icons.add),
  );
}

}
