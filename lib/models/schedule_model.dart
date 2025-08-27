class Schedule {
  final String? id;
  final String title;
  final String description;
  final DateTime dateTime;
  final String category;
  final String priority; // 'high', 'medium', 'low'
  final bool isCompleted;
  final bool hasNotification;
  final DateTime? notificationTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  Schedule({
    this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.category,
    this.priority = 'medium',
    this.isCompleted = false,
    this.hasNotification = true,
    this.notificationTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Convert Schedule to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dateTime': dateTime.millisecondsSinceEpoch,
      'category': category,
      'priority': priority,
      'isCompleted': isCompleted,
      'hasNotification': hasNotification,
      'notificationTime': notificationTime?.millisecondsSinceEpoch,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  // Create Schedule from Map (Firebase data)
  factory Schedule.fromMap(Map<String, dynamic> map, String id) {
    return Schedule(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime'] ?? 0),
      category: map['category'] ?? 'General',
      priority: map['priority'] ?? 'medium',
      isCompleted: map['isCompleted'] ?? false,
      hasNotification: map['hasNotification'] ?? true,
      notificationTime: map['notificationTime'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['notificationTime'])
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  // Copy with method for updating schedule
  Schedule copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dateTime,
    String? category,
    String? priority,
    bool? isCompleted,
    bool? hasNotification,
    DateTime? notificationTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Schedule(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      hasNotification: hasNotification ?? this.hasNotification,
      notificationTime: notificationTime ?? this.notificationTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'Schedule(id: $id, title: $title, dateTime: $dateTime, category: $category, priority: $priority, isCompleted: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Schedule && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Schedule categories
class ScheduleCategory {
  static const String work = 'Work';
  static const String personal = 'Personal';
  static const String health = 'Health';
  static const String education = 'Education';
  static const String social = 'Social';
  static const String general = 'General';

  static List<String> get all => [
    work,
    personal,
    health,
    education,
    social,
    general,
  ];
}

// Schedule priorities
class SchedulePriority {
  static const String high = 'high';
  static const String medium = 'medium';
  static const String low = 'low';

  static List<String> get all => [high, medium, low];
}