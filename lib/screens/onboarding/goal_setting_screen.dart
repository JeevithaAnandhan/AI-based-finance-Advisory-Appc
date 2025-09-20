import 'package:flutter/material.dart';
import '../../utils/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/gradient_container.dart';
import '../../models/goal_model.dart';
import 'profile_setup_screen.dart';

class GoalSettingScreen extends StatefulWidget {
  @override
  State<GoalSettingScreen> createState() => _GoalSettingScreenState();
}

class _GoalSettingScreenState extends State<GoalSettingScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  String selectedGoal = '';
  final TextEditingController _customGoalController = TextEditingController();
  final TextEditingController _targetAmountController = TextEditingController();
  DateTime selectedDate = DateTime.now().add(Duration(days: 365));
  
  final Map<String, String> goalDescriptions = {
    'Emergency Fund': 'Build a safety net for unexpected expenses',
    'Vacation': 'Save for your dream vacation',
    'Buy a Laptop': 'Get the laptop you\'ve been wanting',
    'Buy a Car': 'Save for your first car',
    'House Down Payment': 'Save for your dream home',
    'Custom Goal': 'Create your own savings goal',
  };

  final Map<String, IconData> goalIcons = {
    'Emergency Fund': Icons.security_rounded,
    'Vacation': Icons.flight_rounded,
    'Buy a Laptop': Icons.laptop_rounded,
    'Buy a Car': Icons.directions_car_rounded,
    'House Down Payment': Icons.home_rounded,
    'Custom Goal': Icons.flag_rounded,
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _customGoalController.dispose();
    _targetAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.background,
              AppColors.cardBackground,
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '2 of 3',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 32),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Set Your First\nSavings Goal',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Choose a goal to get started. You can always add more goals later.',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32),
                Expanded(
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildGoalGrid(),
                          SizedBox(height: 24),
                          if (selectedGoal.isNotEmpty) ...[
                            _buildGoalDetails(),
                            SizedBox(height: 32),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Skip for now',
                          onPressed: _skipGoal,
                          backgroundColor: AppColors.surfaceBackground,
                          textColor: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: CustomButton(
                          text: selectedGoal.isEmpty ? 'Select Goal' : 'Continue',
                          onPressed: selectedGoal.isEmpty ? null : _continueWithGoal,
                          gradient: AppColors.primaryGradient,
                          icon: Icons.arrow_forward_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGoalGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      itemCount: goalDescriptions.length,
      itemBuilder: (context, index) {
        final goal = goalDescriptions.keys.elementAt(index);
        final isSelected = selectedGoal == goal;
        
        return GestureDetector(
          onTap: () => setState(() => selectedGoal = goal),
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            child: GradientContainer(
              padding: EdgeInsets.all(20),
              gradient: isSelected 
                  ? AppColors.primaryGradient 
                  : null,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? Colors.white.withOpacity(0.2)
                          : AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      goalIcons[goal]!,
                      size: 32,
                      color: isSelected 
                          ? Colors.white
                          : AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    goal,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected 
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    goalDescriptions[goal]!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected 
                          ? Colors.white.withOpacity(0.8)
                          : AppColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGoalDetails() {
    return GradientContainer(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Goal Details',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 20),
          if (selectedGoal == 'Custom Goal') ...[
            TextField(
              controller: _customGoalController,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Goal Name',
                hintText: 'Enter your custom goal',
                prefixIcon: Icon(Icons.flag_rounded, color: AppColors.primary),
                filled: true,
                fillColor: AppColors.surfaceBackground.withOpacity(0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                labelStyle: TextStyle(color: AppColors.textSecondary),
                hintStyle: TextStyle(color: AppColors.textTertiary),
              ),
            ),
            SizedBox(height: 16),
          ],
          TextField(
            controller: _targetAmountController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Target Amount',
              hintText: '₹ 50,000',
              prefixIcon: Icon(Icons.currency_rupee_rounded, color: AppColors.primary),
              prefixText: '₹ ',
              filled: true,
              fillColor: AppColors.surfaceBackground.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
              labelStyle: TextStyle(color: AppColors.textSecondary),
              hintStyle: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.calendar_today_rounded,
              color: AppColors.primary,
            ),
            title: Text(
              'Target Date',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            subtitle: Text(
              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
            onTap: _selectTargetDate,
          ),
        ],
      ),
    );
  }

  Future<void> _selectTargetDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now().add(Duration(days: 30)),
      lastDate: DateTime.now().add(Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              surface: AppColors.cardBackground,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void _skipGoal() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfileSetupScreen(),
      ),
    );
  }

  void _continueWithGoal() {
    if (selectedGoal.isEmpty) return;

    // Validate custom goal
    if (selectedGoal == 'Custom Goal' && _customGoalController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a custom goal name'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Validate target amount
    final targetAmount = double.tryParse(_targetAmountController.text);
    if (targetAmount == null || targetAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a valid target amount'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Create goal object
    final goalTitle = selectedGoal == 'Custom Goal' 
        ? _customGoalController.text.trim()
        : selectedGoal;

    final goal = GoalModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: goalTitle,
      targetAmount: targetAmount,
      targetDate: selectedDate,
      description: goalDescriptions[selectedGoal],
      category: selectedGoal,
      createdDate: DateTime.now(),
      userId: '', // Will be set in ProfileSetupScreen
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfileSetupScreen(initialGoal: goal),
      ),
    );
  }
}
