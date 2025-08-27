import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/schedule/add_schedule_screen.dart';
import '../screens/schedule/schedule_detail_screen.dart';
import '../models/schedule_model.dart';

class AppRouter {
  static final GoRouter _router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final bool isLoggedIn = FirebaseAuth.instance.currentUser != null;
      final bool isLoggingIn = state.matchedLocation == '/signin' || 
                              state.matchedLocation == '/signup';
      
      // If not logged in and not on auth pages, redirect to sign in
      if (!isLoggedIn && !isLoggingIn) {
        return '/signin';
      }
      
      // If logged in and on auth pages, redirect to home
      if (isLoggedIn && isLoggingIn) {
        return '/home';
      }
      
      return null; // No redirect needed
    },
    routes: [
      // Root route - will redirect based on auth state
      GoRoute(
        path: '/',
        builder: (context, state) => const SizedBox.shrink(),
      ),
      
      // Authentication routes
      GoRoute(
        path: '/signin',
        name: 'signin',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      
      // Main app routes
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      
      // Schedule routes
      GoRoute(
        path: '/add-schedule',
        name: 'add-schedule',
        builder: (context, state) => const AddScheduleScreen(),
      ),
      GoRoute(
        path: '/edit-schedule',
        name: 'edit-schedule',
        builder: (context, state) {
          final schedule = state.extra as Schedule?;
          return AddScheduleScreen(schedule: schedule);
        },
      ),
      GoRoute(
        path: '/schedule-detail',
        name: 'schedule-detail',
        builder: (context, state) {
          final schedule = state.extra as Schedule;
          return ScheduleDetailScreen(schedule: schedule);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Page Not Found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );

  static GoRouter get router => _router;
}

// Extension methods for easier navigation
extension AppRouterExtension on BuildContext {
  // Auth navigation
  void goToSignIn() => go('/signin');
  void goToSignUp() => go('/signup');
  
  // Main navigation
  void goToHome() => go('/home');
  
  // Schedule navigation
  void goToAddSchedule() => go('/add-schedule');
  void goToEditSchedule(Schedule schedule) => 
      go('/edit-schedule', extra: schedule);
  void goToScheduleDetail(Schedule schedule) => 
      go('/schedule-detail', extra: schedule);
  
  // Navigation with replacement
  void goToSignInAndReplace() => pushReplacement('/signin');
  void goToHomeAndReplace() => pushReplacement('/home');
  
  // Back navigation
  void goBackOrHome() {
    if (canPop()) {
      pop();
    } else {
      go('/home');
    }
  }
}