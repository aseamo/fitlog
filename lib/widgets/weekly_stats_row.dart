import 'package:flutter/material.dart';
import '../models/workout.dart';

/// Reusable custom widget (Core Spec #7) showing the rolling 7-day weekly total.
/// Reused on both WorkoutListScreen and AboutScreen.
class WeeklyStatsRow extends StatelessWidget {
  final List<Workout> workouts;
  final DateTime? referenceDate;

  const WeeklyStatsRow({
    super.key,
    required this.workouts,
    this.referenceDate,
  });

  String _toIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final today = referenceDate ?? DateTime.now();
    final weekAgo = _toIsoDate(today.subtract(const Duration(days: 7)));

    // Topic 21 twist: ISO string compareTo + fold computed live inside build.
    final weeklyWorkouts =
        workouts.where((w) => w.date.compareTo(weekAgo) >= 0).toList();
    final totalMinutes =
        weeklyWorkouts.fold<int>(0, (sum, w) => sum + w.minutes);
    final sessionLabel = weeklyWorkouts.length == 1 ? 'session' : 'sessions';

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_fire_department_outlined,
            color: colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'This week: $totalMinutes min · ${weeklyWorkouts.length} $sessionLabel',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
