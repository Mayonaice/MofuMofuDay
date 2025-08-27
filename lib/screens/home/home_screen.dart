import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../services/schedule_service.dart';
import '../../models/schedule_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/cute_app_bar.dart';
import '../../widgets/schedule_card.dart';
import '../auth/sign_in_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  final ScheduleService _scheduleService = ScheduleService();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  User? _currentUser;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _currentUser = FirebaseAuth.instance.currentUser;
    _loadUserData();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    if (_currentUser != null) {
      final authService = Provider.of<AuthService>(context, listen: false);
      final userData = await authService.getUserData(_currentUser!.uid);
      if (mounted) {
        setState(() {
          _userData = userData;
        });
      }
    }
  }

  Future<void> _signOut() async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.signOut();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const SignInScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error signing out: $e'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundDecoration,
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  // Custom App Bar
                  CuteAppBar(
                    title: 'MofuMofu Scheduler 💕',
                    user: _currentUser,
                    onSignOut: _signOut,
                  ),
                  
                  // Main Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Welcome Section
                          _buildWelcomeSection(),
                          
                          const SizedBox(height: 30),
                          
                          // Quick Stats
                          _buildQuickStats(),
                          
                          const SizedBox(height: 30),
                          
                          // Upcoming Schedules
                          _buildUpcomingSchedules(),
                          
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.go('/add-schedule');
        },
        backgroundColor: AppTheme.primaryPink,
        foregroundColor: AppTheme.white,
        icon: const Icon(Icons.add),
        label: Text(
          'Add Schedule',
          style: AppTheme.buttonText.copyWith(fontSize: 14),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    final displayName = _currentUser?.displayName ?? 'User';
    final firstName = displayName.split(' ').first;
    
    return CuteDecorations.cuteContainer(
      child: Row(
        children: [
          // Profile Picture
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryPink.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: _currentUser?.photoURL != null
                ? ClipOval(
                    child: Image.network(
                      _currentUser!.photoURL!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person,
                          color: AppTheme.white,
                          size: 30,
                        );
                      },
                    ),
                  )
                : const Icon(
                    Icons.person,
                    color: AppTheme.white,
                    size: 30,
                  ),
          ),
          
          const SizedBox(width: 16),
          
          // Welcome Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $firstName! 👋',
                  style: AppTheme.headingMedium.copyWith(
                    color: AppTheme.primaryPink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ready to organize your day?',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ),
          
          // Decorative elements
          CuteDecorations.sparkleDecoration(20),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return StreamBuilder<List<Schedule>>(
      stream: _scheduleService.getSchedulesStream(),
      builder: (context, snapshot) {
        final schedules = snapshot.data ?? [];
        final todaySchedules = schedules.where((schedule) {
          final now = DateTime.now();
          return schedule.dateTime.year == now.year &&
                 schedule.dateTime.month == now.month &&
                 schedule.dateTime.day == now.day;
        }).length;
        
        final completedToday = schedules.where((schedule) {
          final now = DateTime.now();
          return schedule.dateTime.year == now.year &&
                 schedule.dateTime.month == now.month &&
                 schedule.dateTime.day == now.day &&
                 schedule.isCompleted;
        }).length;
        
        final upcomingSchedules = schedules.where((schedule) {
          return schedule.dateTime.isAfter(DateTime.now()) && !schedule.isCompleted;
        }).length;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Today',
                todaySchedules.toString(),
                Icons.today,
                AppTheme.primaryPink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Completed',
                completedToday.toString(),
                Icons.check_circle,
                AppTheme.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Upcoming',
                upcomingSchedules.toString(),
                Icons.schedule,
                AppTheme.warning,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 28,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTheme.headingMedium.copyWith(
              color: color,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingSchedules() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Upcoming Schedules ✨',
              style: AppTheme.headingSmall.copyWith(
                color: AppTheme.primaryPink,
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: Navigate to all schedules screen
              },
              child: Text(
                'View All',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.primaryPink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        StreamBuilder<List<Schedule>>(
          stream: _scheduleService.getSchedulesStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.primaryPink,
                ),
              );
            }
            
            if (snapshot.hasError) {
              return CuteDecorations.cuteContainer(
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppTheme.error,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading schedules',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.error,
                      ),
                    ),
                  ],
                ),
              );
            }
            
            final schedules = snapshot.data ?? [];
            final upcomingSchedules = schedules
                .where((schedule) => schedule.dateTime.isAfter(DateTime.now()))
                .take(5)
                .toList();
            
            if (upcomingSchedules.isEmpty) {
              return CuteDecorations.cuteContainer(
                child: Column(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      color: AppTheme.lightPink,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No upcoming schedules',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the + button to add your first schedule!',
                      style: AppTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }
            
            return Column(
              children: upcomingSchedules.map((schedule) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ScheduleCard(
                    schedule: schedule,
                    onTap: () {
                      context.go('/schedule-detail', extra: schedule);
                    },
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}