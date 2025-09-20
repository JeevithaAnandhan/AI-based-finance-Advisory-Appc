import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../utils/colors.dart';
import '../../widgets/gradient_container.dart';
import '../../models/user_model.dart';
import '../../models/expense_model.dart';
import '../../services/hive_service.dart';
import '../../services/ai_recommendation_service.dart';
import '../expenses/add_expense_screen.dart';

class AnalyticsScreen extends StatefulWidget {
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late List<Animation<double>> _cardAnimations;

  UserModel? _currentUser;
  List<ExpenseModel> _expenses = [];
  String _selectedPeriod = 'This Month';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
    _initAnimations();
  }

  void _loadData() {
    _currentUser = HiveService.getCurrentUser();
    if (_currentUser != null) {
      _expenses = HiveService.getUserExpenses(_currentUser!.id);
    }
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );

    _cardAnimations = List.generate(
      6,
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.1,
            (index * 0.1) + 0.6,
            curve: Curves.easeOutBack,
          ),
        ),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.accent.withOpacity(0.05),
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(),
                    _buildCategoriesTab(),
                    _buildTrendsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.analytics_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Analytics',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Your financial insights',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list_rounded, color: AppColors.textPrimary),
            itemBuilder: (context) => [
              'This Month',
              'Last Month',
              'Last 3 Months',
              'This Year',
            ].map((period) => PopupMenuItem(
              value: period,
              child: Text(period),
            )).toList(),
            onSelected: (period) {
              setState(() {
                _selectedPeriod = period;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          gradient: AppColors.accentGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        tabs: [
          Tab(text: 'Overview'),
          Tab(text: 'Categories'),
          Tab(text: 'Trends'),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          _buildStatsCards(),
          SizedBox(height: 20),
          _buildSpendingChart(),
          SizedBox(height: 20),
          _buildAIInsights(),
          SizedBox(height: 20),
          _buildRecentExpenses(),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    final totalSpent = _currentUser?.getTotalSpentThisMonth(_expenses) ?? 0;
    final balance = _currentUser?.getCurrentBalance(_expenses) ?? 0;
    final transactionCount = _getFilteredExpenses().length;
    
    return AnimatedBuilder(
      animation: _cardAnimations[0],
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimations[0].value,
          child: Opacity(
            opacity: _cardAnimations[0].value,
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Spent',
                    '₹ ${totalSpent.toStringAsFixed(0)}',
                    Icons.trending_down_rounded,
                    AppColors.error,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Remaining',
                    '₹ ${balance.toStringAsFixed(0)}',
                    Icons.account_balance_wallet_rounded,
                    AppColors.success,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Transactions',
                    '$transactionCount',
                    Icons.receipt_long_rounded,
                    AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return GradientContainer(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingChart() {
    if (_currentUser == null) return _buildEmptyChart();
    
    final categorySpending = _currentUser!.getCategoryWiseSpending(_expenses);
    if (categorySpending.isEmpty) return _buildEmptyChart();

    return AnimatedBuilder(
      animation: _cardAnimations[1],
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimations[1].value,
          child: Opacity(
            opacity: _cardAnimations[1].value,
            child: GradientContainer(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spending Breakdown',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 4,
                        centerSpaceRadius: 60,
                        sections: _getPieChartSections(categorySpending),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  _buildChartLegend(categorySpending),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<PieChartSectionData> _getPieChartSections(Map<String, double> spending) {
    final total = spending.values.fold(0.0, (sum, amount) => sum + amount);
    final colors = AppColors.categoryColors;
    
    return spending.entries.map((entry) {
      final index = spending.keys.toList().indexOf(entry.key);
      final percentage = (entry.value / total) * 100;
      
      return PieChartSectionData(
        color: colors[index % colors.length],
        value: entry.value,
        title: '${percentage.toInt()}%',
        radius: 50,
        titleStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildChartLegend(Map<String, double> spending) {
    final colors = AppColors.categoryColors;
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: spending.entries.map((entry) {
        final index = spending.keys.toList().indexOf(entry.key);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: colors[index % colors.length],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            SizedBox(width: 8),
            Text(
              entry.key,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 4),
            Text(
              '₹${entry.value.toInt()}',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildEmptyChart() {
    return AnimatedBuilder(
      animation: _cardAnimations[1],
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimations[1].value,
          child: Opacity(
            opacity: _cardAnimations[1].value,
            child: GradientContainer(
              padding: EdgeInsets.all(40),
              child: Column(
                children: [
                  Icon(
                    Icons.pie_chart_outline_rounded,
                    size: 80,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No Data Available',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start adding expenses to see analytics',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      final result = await Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => AddExpenseScreen()),
                      );
                      if (result == true) {
                        setState(() {
                          _loadData();
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Add Expense'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAIInsights() {
    if (_currentUser == null) return SizedBox();
    
    final goals = HiveService.getUserGoals(_currentUser!.id);
    final recommendations = AIRecommendationService.getSmartRecommendations(_currentUser!, _expenses, goals);
    if (recommendations.isEmpty) return SizedBox();

    return AnimatedBuilder(
      animation: _cardAnimations[2],
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimations[2].value,
          child: Opacity(
            opacity: _cardAnimations[2].value,
            child: GradientContainer(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.psychology_rounded,
                        color: AppColors.accent,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'AI Insights',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  ...recommendations.take(2).map((recommendation) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.accent.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        recommendation,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoriesTab() {
    final categorySpending = _currentUser?.getCategoryWiseSpending(_expenses) ?? {};
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          _buildCategoryChart(),
          SizedBox(height: 20),
          _buildCategoryList(categorySpending),
        ],
      ),
    );
  }

  Widget _buildCategoryChart() {
    if (_currentUser == null) return _buildEmptyChart();
    
    final categorySpending = _currentUser!.getCategoryWiseSpending(_expenses);
    if (categorySpending.isEmpty) return _buildEmptyChart();

    return AnimatedBuilder(
      animation: _cardAnimations[3],
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimations[3].value,
          child: Opacity(
            opacity: _cardAnimations[3].value,
            child: GradientContainer(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Category Analysis',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    height: 250,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: categorySpending.values.isNotEmpty 
                            ? categorySpending.values.reduce((a, b) => a > b ? a : b) * 1.2
                            : 1000,
                        barTouchData: BarTouchData(enabled: false),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final categories = categorySpending.keys.toList();
                                if (value.toInt() >= 0 && value.toInt() < categories.length) {
                                  return Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: Text(
                                      categories[value.toInt()].split(' ')[0],
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 10,
                                      ),
                                    ),
                                  );
                                }
                                return Text('');
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: _getBarGroups(categorySpending),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<BarChartGroupData> _getBarGroups(Map<String, double> spending) {
    final colors = AppColors.categoryColors;
    return spending.entries.map((entry) {
      final index = spending.keys.toList().indexOf(entry.key);
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: entry.value,
            color: colors[index % colors.length],
            width: 20,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }

  Widget _buildCategoryList(Map<String, double> categorySpending) {
    if (categorySpending.isEmpty) {
      return GradientContainer(
        padding: EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(
              Icons.category_outlined,
              size: 60,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 16),
            Text(
              'No category data',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    final sortedEntries = categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return GradientContainer(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Category Breakdown',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16),
          ...sortedEntries.map((entry) => _buildCategoryItem(
            entry.key,
            entry.value,
            categorySpending.values.fold(0.0, (sum, amount) => sum + amount),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String category, double amount, double total) {
    final percentage = total > 0 ? (amount / total) * 100 : 0;
    final color = AppColors.categoryColors[
        category.hashCode % AppColors.categoryColors.length];

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getCategoryIcon(category),
                  color: color,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${percentage.toInt()}% of total',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '₹ ${amount.toStringAsFixed(0)}',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          _buildTrendsChart(),
          SizedBox(height: 20),
          _buildSpendingTrends(),
        ],
      ),
    );
  }

  Widget _buildTrendsChart() {
    return AnimatedBuilder(
      animation: _cardAnimations[4],
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimations[4].value,
          child: Opacity(
            opacity: _cardAnimations[4].value,
            child: GradientContainer(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spending Trends',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    height: 200,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(show: false),
                        titlesData: FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _generateTrendSpots(),
                            isCurved: true,
                            gradient: AppColors.primaryGradient,
                            barWidth: 3,
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: AppColors.primaryGradient.colors
                                    .map((c) => c.withOpacity(0.3))
                                    .toList(),
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<FlSpot> _generateTrendSpots() {
    return [
      FlSpot(0, 1000),
      FlSpot(1, 1500),
      FlSpot(2, 1200),
      FlSpot(3, 1800),
      FlSpot(4, 1400),
      FlSpot(5, 2000),
      FlSpot(6, 1600),
    ];
  }

  Widget _buildSpendingTrends() {
    return GradientContainer(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Key Insights',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16),
          _buildTrendItem(
            'Average Daily Spending',
            '₹ ${((_currentUser?.getTotalSpentThisMonth(_expenses) ?? 0) / 30).toStringAsFixed(0)}',
            Icons.trending_up_rounded,
            AppColors.primary,
          ),
          _buildTrendItem(
            'Most Expensive Category',
            _getMostExpensiveCategory(),
            Icons.category_rounded,
            AppColors.error,
          ),
          _buildTrendItem(
            'Savings Rate',
            '${_getSavingsRate()}%',
            Icons.savings_rounded,
            AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildTrendItem(String title, String value, IconData icon, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentExpenses() {
    final recentExpenses = _getFilteredExpenses().take(5).toList();
    
    return AnimatedBuilder(
      animation: _cardAnimations[5],
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimations[5].value,
          child: Opacity(
            opacity: _cardAnimations[5].value,
            child: GradientContainer(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Expenses',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 16),
                  if (recentExpenses.isEmpty)
                    Center(
                      child: Text(
                        'No recent expenses',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    )
                  else
                    ...recentExpenses.map((expense) => _buildExpenseItem(expense)).toList(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildExpenseItem(ExpenseModel expense) {
    final categoryColor = AppColors.categoryColors[
        expense.category.hashCode % AppColors.categoryColors.length];

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: categoryColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getCategoryIcon(expense.category),
              color: categoryColor,
              size: 16,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  expense.category,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹ ${expense.amount.toStringAsFixed(0)}',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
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

  List<ExpenseModel> _getFilteredExpenses() {
    final now = DateTime.now();
    return _expenses.where((expense) {
      switch (_selectedPeriod) {
        case 'This Month':
          return expense.date.month == now.month && expense.date.year == now.year;
        case 'Last Month':
          final lastMonth = DateTime(now.year, now.month - 1);
          return expense.date.month == lastMonth.month && expense.date.year == lastMonth.year;
        case 'Last 3 Months':
          final threeMonthsAgo = DateTime(now.year, now.month - 3);
          return expense.date.isAfter(threeMonthsAgo);
        case 'This Year':
          return expense.date.year == now.year;
        default:
          return true;
      }
    }).toList();
  }

  String _getMostExpensiveCategory() {
    if (_currentUser == null) return 'N/A';
    final spending = _currentUser!.getCategoryWiseSpending(_expenses);
    if (spending.isEmpty) return 'N/A';
    
    final maxEntry = spending.entries.reduce((a, b) => a.value > b.value ? a : b);
    return maxEntry.key;
  }

  int _getSavingsRate() {
    if (_currentUser == null) return 0;
    final salary = _currentUser!.monthlySalary;
    final spent = _currentUser!.getTotalSpentThisMonth(_expenses);
    if (salary == 0) return 0;
    return (((salary - spent) / salary) * 100).round();
  }
}
