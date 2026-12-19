import 'package:flutter/material.dart';

import '../models/workout.dart';

/// Reusable custom widget (Core Spec #7) showing the rolling 7-day weekly total.
/// Reused on both WorkoutListScreen and AboutScreen.
class WeeklyStatsRow extends StatelessWidget {
  static const int _weeklyGoalMinutes = 150;
  final List<Workout> workouts;
  final DateTime? referenceDate;

  const WeeklyStatsRow({super.key, required this.workouts, this.referenceDate});

  String _toIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  List<Workout> _weeklyWorkouts(DateTime today) {
    final weekAgo = _toIsoDate(today.subtract(const Duration(days: 7)));
    return workouts.where((w) => w.date.compareTo(weekAgo) >= 0).toList();
  }

  int _totalMinutes(List<Workout> list) {
    return list.fold<int>(0, (sum, w) => sum + w.minutes);
  }

  @override
  Widget build(BuildContext context) {
    final today = referenceDate ?? DateTime.now();

    // Topic 21 twist: ISO string compareTo + fold computed live inside build.
    final weeklyWorkouts = _weeklyWorkouts(today);
    final totalMinutes = _totalMinutes(weeklyWorkouts);
    final sessionCount = weeklyWorkouts.length;
    final sessionLabel = sessionCount == 1 ? 'session' : 'sessions';
    final avgMinutes = sessionCount == 0
        ? 0
        : (totalMinutes / sessionCount).round();
    final progress = (totalMinutes / _weeklyGoalMinutes).clamp(0.0, 1.0);
    final subtitle = sessionCount == 0
        ? 'No workouts logged in the last 7 days'
        : 'Avg $avgMinutes min/session · Goal $_weeklyGoalMinutes min';
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tingkat 1: Ikon di kiri + 2 baris teks di kanan
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: colorScheme.primary,
                child: Icon(
                  Icons.local_fire_department_outlined,
                  size: 20,
                  color: colorScheme.onPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This week: $totalMinutes min · $sessionCount $sessionLabel',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colorScheme.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Tingkat 2: Progress bar sasaran mingguan
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: colorScheme.onPrimaryContainer.withValues(
                alpha: 0.15,
              ),
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
