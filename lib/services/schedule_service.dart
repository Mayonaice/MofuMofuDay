import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/schedule_model.dart';

class ScheduleService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user's schedules reference
  DatabaseReference? get _userSchedulesRef {
    final user = _auth.currentUser;
    if (user != null) {
      return _database.child('schedules').child(user.uid);
    }
    return null;
  }

  // Add new schedule
  Future<String?> addSchedule(Schedule schedule) async {
    try {
      final ref = _userSchedulesRef;
      if (ref == null) return null;

      final newScheduleRef = ref.child('items').push();
      await newScheduleRef.set(schedule.toMap());
      return newScheduleRef.key;
    } catch (e) {
      print('Error adding schedule: $e');
      return null;
    }
  }

  // Update schedule
  Future<bool> updateSchedule(String scheduleId, Schedule schedule) async {
    try {
      final ref = _userSchedulesRef;
      if (ref == null) return false;

      await ref.child('items').child(scheduleId).update(schedule.toMap());
      return true;
    } catch (e) {
      print('Error updating schedule: $e');
      return false;
    }
  }

  // Delete schedule
  Future<bool> deleteSchedule(String scheduleId) async {
    try {
      final ref = _userSchedulesRef;
      if (ref == null) return false;

      await ref.child('items').child(scheduleId).remove();
      return true;
    } catch (e) {
      print('Error deleting schedule: $e');
      return false;
    }
  }

  // Get all schedules for current user
  Future<List<Schedule>> getSchedules() async {
    try {
      final ref = _userSchedulesRef;
      if (ref == null) return [];

      final snapshot = await ref.child('items').get();
      if (!snapshot.exists) return [];

      final List<Schedule> schedules = [];
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      
      data.forEach((key, value) {
        final schedule = Schedule.fromMap(Map<String, dynamic>.from(value), key);
        schedules.add(schedule);
      });

      // Sort by date and time
      schedules.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      return schedules;
    } catch (e) {
      print('Error getting schedules: $e');
      return [];
    }
  }

  // Listen to schedules changes
  Stream<List<Schedule>> getSchedulesStream() {
    final ref = _userSchedulesRef;
    if (ref == null) return Stream.value([]);

    return ref.child('items').onValue.map((event) {
      if (!event.snapshot.exists) return <Schedule>[];

      final List<Schedule> schedules = [];
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      
      data.forEach((key, value) {
        final schedule = Schedule.fromMap(Map<String, dynamic>.from(value), key);
        schedules.add(schedule);
      });

      // Sort by date and time
      schedules.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      return schedules;
    });
  }

  // Get schedules for specific date
  Future<List<Schedule>> getSchedulesForDate(DateTime date) async {
    try {
      final allSchedules = await getSchedules();
      return allSchedules.where((schedule) {
        return schedule.dateTime.year == date.year &&
               schedule.dateTime.month == date.month &&
               schedule.dateTime.day == date.day;
      }).toList();
    } catch (e) {
      print('Error getting schedules for date: $e');
      return [];
    }
  }

  // Get upcoming schedules
  Future<List<Schedule>> getUpcomingSchedules({int limit = 10}) async {
    try {
      final allSchedules = await getSchedules();
      final now = DateTime.now();
      
      final upcomingSchedules = allSchedules.where((schedule) {
        return schedule.dateTime.isAfter(now);
      }).take(limit).toList();
      
      return upcomingSchedules;
    } catch (e) {
      print('Error getting upcoming schedules: $e');
      return [];
    }
  }
}