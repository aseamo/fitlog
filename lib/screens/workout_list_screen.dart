import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../widgets/weekly_stats_row.dart';
import 'about_screen.dart';
import 'workout_detail_screen.dart';
import 'workout_form_screen.dart';

/// Screen 1: Main workout list displaying dummy data, weekly twist, and navigation.
class WorkoutListScreen extends StatefulWidget {
  const WorkoutListScreen({super.key});

  @override
  State<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends State<WorkoutListScreen> {
  final List<Workout> _workouts = List<Workout>.from(sampleWorkouts())
    ..sort((a, b) => b.date.compareTo(a.date));

  final TextEditingController _searchController = TextEditingController();
  String _selectedIntensity = 'All';

  static const List<String> _intensities = [
    'All',
    'Light',
    'Moderate',
    'Hard',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _intensityColor(String intensity) {
    switch (intensity) {
      case 'Light':
        return Colors.green.shade700;
      case 'Moderate':
        return Colors.orange.shade800;
      case 'Hard':
        return Colors.red.shade700;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO (Milestone 2): Combine live search text with intensity filter & E2 sort menu.
    final visibleWorkouts = _selectedIntensity == 'All'
        ? _workouts
        : _workouts.where((w) => w.intensity == _selectedIntensity).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('FitLog'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About FitLog',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AboutScreen(workouts: _workouts),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search workouts...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (_) {
                // TODO (Milestone 2): filter list as you type.
              },
            ),
            const SizedBox(height: 10),
            WeeklyStatsRow(workouts: _workouts),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _intensities.map((level) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(level),
                      selected: _selectedIntensity == level,
                      onSelected: (_) {
                        setState(() => _selectedIntensity = level);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: visibleWorkouts.length,
                itemBuilder: (context, index) {
                  final workout = visibleWorkouts[index];
                  final badgeColor = _intensityColor(workout.intensity);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Icon(
                        workout.isFavourite ? Icons.star : Icons.star_border,
                        color: workout.isFavourite ? Colors.amber.shade700 : null,
                      ),
                      title: Text(
                        workout.activity,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Text(workout.date),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                workout.intensity,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: badgeColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${workout.minutes} min',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryContainer,
                          ),
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WorkoutDetailScreen(workout: workout),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WorkoutFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Log'),
      ),
    );
  }
}
