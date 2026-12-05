import 'package:flutter/material.dart';
import '../models/workout.dart';
import 'workout_form_screen.dart';

/// Screen 2: Shows full details of a single workout plus Favourite, Edit, and Delete actions.
class WorkoutDetailScreen extends StatefulWidget {
  final Workout workout;
  final Future<void> Function(Workout updated) onUpdated;
  final Future<void> Function(Workout deleted) onDeleted;

  const WorkoutDetailScreen({
    super.key,
    required this.workout,
    required this.onUpdated,
    required this.onDeleted,
  });

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  late Workout _workout = widget.workout;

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

  Future<void> _toggleFavourite() async {
    final updated = _workout.copyWith(isFavourite: !_workout.isFavourite);
    setState(() => _workout = updated);
    await widget.onUpdated(updated);
  }

  Future<void> _handleEdit() async {
    final updated = await Navigator.push<Workout>(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutFormScreen(existingWorkout: _workout),
      ),
    );

    if (updated != null) {
      await widget.onUpdated(updated);
      if (!mounted) return;
      setState(() => _workout = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout updated')),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete workout?'),
        content: Text("Remove '${_workout.activity}' from your fitness log?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.onDeleted(_workout);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final badgeColor = _intensityColor(_workout.intensity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Detail'),
        actions: [
          IconButton(
            icon: Icon(
              _workout.isFavourite ? Icons.star : Icons.star_border,
              color: _workout.isFavourite ? Colors.amber.shade700 : null,
            ),
            tooltip: _workout.isFavourite
                ? 'Unpin favourite'
                : 'Pin as favourite',
            onPressed: _toggleFavourite,
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: _handleEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            _workout.activity,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${_workout.minutes} min',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          avatar: const Icon(Icons.calendar_today, size: 16),
                          label: Text(_workout.date),
                        ),
                        Chip(
                          avatar: Icon(Icons.speed, size: 16, color: badgeColor),
                          label: Text(
                            _workout.intensity,
                            style: TextStyle(
                              color: badgeColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Chip(
                          avatar: Icon(
                            _workout.isFavourite ? Icons.star : Icons.star_border,
                            size: 16,
                            color: _workout.isFavourite
                                ? Colors.amber.shade700
                                : null,
                          ),
                          label: Text(
                            _workout.isFavourite ? 'Favourite' : 'Not pinned',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Session Note',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _workout.note.trim().isEmpty
                          ? 'No notes added.'
                          : _workout.note,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
