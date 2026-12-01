import 'package:flutter/material.dart';
import '../models/workout.dart';

/// Screen 3: Add / Edit workout form (Milestone 1 UI + navigation shell).
class WorkoutFormScreen extends StatefulWidget {
  final Workout? existingWorkout;

  const WorkoutFormScreen({super.key, this.existingWorkout});

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _activityController;
  late final TextEditingController _minutesController;
  late final TextEditingController _dateController;
  late final TextEditingController _noteController;
  late String _intensity;

  static const List<String> _intensities = ['Light', 'Moderate', 'Hard'];

  String _todayIso() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.existingWorkout;
    _activityController = TextEditingController(text: existing?.activity ?? '');
    _minutesController = TextEditingController(
      text: existing != null ? existing.minutes.toString() : '',
    );
    _dateController = TextEditingController(
      text: existing?.date ?? _todayIso(),
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _intensity = existing?.intensity ?? 'Moderate';
  }

  @override
  void dispose() {
    _activityController.dispose();
    _minutesController.dispose();
    _dateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleSave() {
    // TODO (Milestone 2): Validate form rules (minutes 1..600, non-empty activity & date)
    // and return the saved Workout to update state + shared_preferences.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Milestone 1 preview — validation & saving coming in Milestone 2',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingWorkout != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Workout' : 'Log Workout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _activityController,
                decoration: const InputDecoration(
                  labelText: 'Activity *',
                  hintText: 'e.g. Futsal, Evening jog',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _minutesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Minutes *',
                  hintText: '1 to 600',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(
                  labelText: 'Date (yyyy-MM-dd) *',
                  hintText: '2026-12-04',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _intensity,
                decoration: const InputDecoration(
                  labelText: 'Intensity',
                  border: OutlineInputBorder(),
                ),
                items: _intensities
                    .map(
                      (level) => DropdownMenuItem(
                        value: level,
                        child: Text(level),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _intensity = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'e.g. with Mahallah Ali team',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _handleSave,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Save Workout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
