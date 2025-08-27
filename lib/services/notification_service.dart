import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/schedule_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Initialize timezone
    tz.initializeTimeZones();
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for Android 13+
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }

    final IOSFlutterLocalNotificationsPlugin? iosImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    if (iosImplementation != null) {
      await iosImplementation.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  void _onNotificationTapped(NotificationResponse notificationResponse) {
    // Handle notification tap
    // You can navigate to specific screen based on payload
    final String? payload = notificationResponse.payload;
    if (payload != null) {
      // Handle navigation based on payload
      print('Notification tapped with payload: $payload');
    }
  }

  Future<void> scheduleNotification(Schedule schedule) async {
    if (!schedule.hasNotification || schedule.notificationTime == null || schedule.id == null) {
      return;
    }

    final int notificationId = schedule.id!.hashCode;
    final DateTime scheduledDate = schedule.notificationTime!;
    
    // Don't schedule notifications for past dates
    if (scheduledDate.isBefore(DateTime.now())) {
      return;
    }

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'schedule_channel',
      'Schedule Notifications',
      channelDescription: 'Notifications for scheduled tasks',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
color: const Color(0xFFFF69B4), // Pink color
      playSound: true,
      enableVibration: true,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      notificationId,
      '📅 ${schedule.title}',
      schedule.description.isNotEmpty 
          ? schedule.description 
          : 'You have a scheduled task',
      tz.TZDateTime.from(scheduledDate, tz.local),
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: schedule.id,
    );
  }

  Future<void> cancelNotification(String? scheduleId) async {
    if (scheduleId == null) return;
    final int notificationId = scheduleId.hashCode;
    await _flutterLocalNotificationsPlugin.cancel(notificationId);
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'instant_channel',
      'Instant Notifications',
      channelDescription: 'Instant notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
color: const Color(0xFFFF69B4),
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  Future<void> rescheduleNotification(Schedule schedule) async {
    // Cancel existing notification
    await cancelNotification(schedule.id);
    
    // Schedule new notification
    await scheduleNotification(schedule);
  }

  // Helper method to get notification time options
  static List<String> getNotificationTimeOptions() {
    return [
      'At time of event',
      '5 minutes before',
      '10 minutes before',
      '15 minutes before',
      '30 minutes before',
      '1 hour before',
      '2 hours before',
      '1 day before',
    ];
  }

  // Helper method to calculate notification time based on option
  static DateTime? calculateNotificationTime(
    DateTime scheduleDateTime,
    String notificationOption,
  ) {
    switch (notificationOption) {
      case 'At time of event':
        return scheduleDateTime;
      case '5 minutes before':
        return scheduleDateTime.subtract(const Duration(minutes: 5));
      case '10 minutes before':
        return scheduleDateTime.subtract(const Duration(minutes: 10));
      case '15 minutes before':
        return scheduleDateTime.subtract(const Duration(minutes: 15));
      case '30 minutes before':
        return scheduleDateTime.subtract(const Duration(minutes: 30));
      case '1 hour before':
        return scheduleDateTime.subtract(const Duration(hours: 1));
      case '2 hours before':
        return scheduleDateTime.subtract(const Duration(hours: 2));
      case '1 day before':
        return scheduleDateTime.subtract(const Duration(days: 1));
      default:
        return scheduleDateTime;
    }
  }
}