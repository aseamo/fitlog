import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout.dart';

/// Persists workouts locally as JSON using shared_preferences.
class WorkoutStorage {
  static const String _key = 'workouts';

  /// Loads workouts from shared_preferences, seeding the 5 official items on first launch.
  /// If the stored data is corrupted or in an old format, falls back to the
  /// sample workouts instead of throwing, so the list screen never hangs on loading.
  Future<List<Workout>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      return List<Workout>.from(sampleWorkouts());
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Workout.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Bad JSON (FormatException) or wrong field types (TypeError).
      return List<Workout>.from(sampleWorkouts());
    }
  }

  /// Saves the complete workout list to shared_preferences.
  Future<void> save(List<Workout> workouts) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(workouts.map((w) => w.toJson()).toList());
    await prefs.setString(_key, encoded);
  }
}
