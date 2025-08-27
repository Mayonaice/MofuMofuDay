import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/schedule_model.dart';
import '../utils/app_theme.dart';
import '../services/schedule_service.dart';

class ScheduleCard extends StatefulWidget {
  final Schedule schedule;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;

  const ScheduleCard({
    super.key,
    required this.schedule,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.showActions = true,
  });

  @override
  State<ScheduleCard> createState() => _ScheduleCardState();
}

class _ScheduleCardState extends State<ScheduleCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  final ScheduleService _scheduleService = ScheduleService();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getPriorityColor() {
    switch (widget.schedule.priority) {
      case 'high':
        return AppTheme.error;
      case 'medium':
        return AppTheme.warning;
      case 'low':
        return AppTheme.success;
      default:
        return AppTheme.warning;
    }
  }

  Color _getCategoryColor() {
    switch (widget.schedule.category) {
      case 'work':
        return AppTheme.primaryPink;
      case 'personal':
        return AppTheme.lightPink;
      case 'health':
        return AppTheme.success;
      case 'education':
        return AppTheme.primaryPink;
      case 'social':
        return AppTheme.warning;
      case 'general':
        return AppTheme.textLight;
      default:
        return AppTheme.textLight;
    }
  }

  IconData _getCategoryIcon() {
    switch (widget.schedule.category) {
      case 'work':
        return Icons.work_outline;
      case 'personal':
        return Icons.person_outline;
      case 'health':
        return Icons.favorite_outline;
      case 'education':
        return Icons.school_outlined;
      case 'social':
        return Icons.people_outline;
      case 'general':
        return Icons.more_horiz;
      default:
        return Icons.more_horiz;
    }
  }

  String _getTimeUntil() {
    final now = DateTime.now();
    final difference = widget.schedule.dateTime.difference(now);
    
    if (difference.isNegative) {
      return 'Overdue';
    }
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d left';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h left';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m left';
    } else {
      return 'Now';
    }
  }

  Future<void> _toggleComplete() async {
    try {
      final updatedSchedule = widget.schedule.copyWith(
        isCompleted: !widget.schedule.isCompleted,
        updatedAt: DateTime.now(),
      );
      await _scheduleService.updateSchedule(updatedSchedule.id!, updatedSchedule);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.schedule.isCompleted
                  ? 'Schedule marked as incomplete'
                  : 'Schedule completed! 🎉',
            ),
            backgroundColor: widget.schedule.isCompleted
                ? AppTheme.warning
                : AppTheme.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating schedule: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOverdue = widget.schedule.dateTime.isBefore(DateTime.now()) &&
        !widget.schedule.isCompleted;
    
    return GestureDetector(
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) => _animationController.reverse(),
      onTapCancel: () => _animationController.reverse(),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: widget.schedule.isCompleted
                    ? AppTheme.success.withOpacity(0.1)
                    : isOverdue
                        ? AppTheme.error.withOpacity(0.1)
                        : AppTheme.primaryPink.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
            border: widget.schedule.isCompleted
                ? Border.all(
                    color: AppTheme.success.withOpacity(0.3),
                    width: 1,
                  )
                : isOverdue
                    ? Border.all(
                        color: AppTheme.error.withOpacity(0.3),
                        width: 1,
                      )
                    : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    // Category Icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _getCategoryColor().withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getCategoryIcon(),
                        color: _getCategoryColor(),
                        size: 20,
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // Title and Category
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.schedule.title,
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: widget.schedule.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: widget.schedule.isCompleted
                                  ? AppTheme.textLight
                                  : AppTheme.textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.schedule.category.toUpperCase(),
                            style: AppTheme.bodySmall.copyWith(
                              color: _getCategoryColor(),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Priority Indicator
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _getPriorityColor(),
                        shape: BoxShape.circle,
                      ),
                    ),
                    
                    const SizedBox(width: 8),
                    
                    // Complete Checkbox
                    GestureDetector(
                      onTap: _toggleComplete,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          widget.schedule.isCompleted
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: widget.schedule.isCompleted
                              ? AppTheme.success
                              : AppTheme.textLight,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                
                // Description
                if (widget.schedule.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    widget.schedule.description,
                    style: AppTheme.bodyMedium.copyWith(
                      color: widget.schedule.isCompleted
                          ? AppTheme.textLight
                          : AppTheme.textLight,
                      decoration: widget.schedule.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                
                const SizedBox(height: 12),
                
                // Footer Row
                Row(
                  children: [
                    // Date and Time
                    Icon(
                      Icons.access_time,
                      color: isOverdue ? AppTheme.error : AppTheme.textLight,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM dd, HH:mm').format(widget.schedule.dateTime),
                      style: AppTheme.bodySmall.copyWith(
                        color: isOverdue ? AppTheme.error : AppTheme.textLight,
                        fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Time Until
                    if (!widget.schedule.isCompleted) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isOverdue
                              ? AppTheme.error.withOpacity(0.1)
                              : AppTheme.primaryPink.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getTimeUntil(),
                          style: AppTheme.bodySmall.copyWith(
                            color: isOverdue ? AppTheme.error : AppTheme.primaryPink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    
                    const Spacer(),
                    
                    // Notification Indicator
                    if (widget.schedule.hasNotification)
                      Icon(
                        Icons.notifications_active,
                        color: AppTheme.warning,
                        size: 16,
                      ),
                    
                    // Actions Menu
                    if (widget.showActions)
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          switch (value) {
                            case 'edit':
                              widget.onEdit?.call();
                              break;
                            case 'delete':
                              widget.onDelete?.call();
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.edit_outlined,
                                  color: AppTheme.primaryPink,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Edit',
                                  style: AppTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline,
                                  color: AppTheme.error,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Delete',
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        child: Icon(
                          Icons.more_vert,
                          color: AppTheme.textLight,
                          size: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}