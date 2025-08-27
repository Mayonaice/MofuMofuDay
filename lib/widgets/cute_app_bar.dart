import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../utils/app_theme.dart';

class CuteAppBar extends StatelessWidget {
  final String title;
  final User? user;
  final VoidCallback? onSignOut;
  final List<Widget>? actions;
  final bool showBackButton;

  const CuteAppBar({
    super.key,
    required this.title,
    this.user,
    this.onSignOut,
    this.actions,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPink.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Back button or menu
          if (showBackButton)
            GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: AppTheme.white,
                  size: 20,
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.menu,
                color: AppTheme.white,
                size: 24,
              ),
            ),
          
          const SizedBox(width: 16),
          
          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.headingMedium.copyWith(
                    color: AppTheme.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (user != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Welcome back! 💕',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Actions or Profile
          if (actions != null)
            ...actions!
          else if (user != null && onSignOut != null)
            _buildProfileMenu(context),
        ],
      ),
    );
  }

  Widget _buildProfileMenu(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'profile':
            // TODO: Navigate to profile screen
            break;
          case 'settings':
            // TODO: Navigate to settings screen
            break;
          case 'logout':
            _showLogoutDialog(context);
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              const Icon(
                Icons.person_outline,
                color: AppTheme.primaryPink,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'Profile',
                style: AppTheme.bodyMedium,
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'settings',
          child: Row(
            children: [
              const Icon(
                Icons.settings_outlined,
                color: AppTheme.primaryPink,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'Settings',
                style: AppTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              const Icon(
                Icons.logout,
                color: AppTheme.error,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'Sign Out',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.error,
                ),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: AppTheme.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: CircleAvatar(
          radius: 20,
          backgroundColor: AppTheme.white,
          backgroundImage: user?.photoURL != null
              ? NetworkImage(user!.photoURL!)
              : null,
          child: user?.photoURL == null
              ? Icon(
                  Icons.person,
                  color: AppTheme.primaryPink,
                  size: 20,
                )
              : null,
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 8,
      color: AppTheme.white,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.logout,
                color: AppTheme.primaryPink,
              ),
              const SizedBox(width: 12),
              Text(
                'Sign Out',
                style: AppTheme.headingSmall.copyWith(
                  color: AppTheme.primaryPink,
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to sign out?',
            style: AppTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: Text(
                'Cancel',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textLight,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                context.pop();
                onSignOut?.call();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPink,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Sign Out',
                style: AppTheme.buttonText,
              ),
            ),
          ],
        );
      },
    );
  }
}