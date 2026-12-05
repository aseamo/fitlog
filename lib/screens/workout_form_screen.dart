import 'package:flutter/material.dart';
import '../models/workout.dart';

/// Screen 3: Add / Edit workout form with validation rules (Core Spec #6).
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
  static final RegExp _isoDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  String _formatIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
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
      text: existing?.date ?? _formatIsoDate(DateTime.now()),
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

  String? _validateActivity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a workout activity';
    }
    return null;
  }

  String? _validateMinutes(String? value) {
    final trimmed = value?.trim() ?? '';
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1 || parsed > 600) {
      return 'Enter a whole number between 1 and 600';
    }
    return null;
  }

  String? _validateDate(String? value) {
    final trimmed = value?.trim() ?? '';
    if (!_isoDatePattern.hasMatch(trimmed)) {
      return 'Use valid yyyy-MM-dd date (e.g. 2026-12-04)';
    }
    final parts = trimmed.split('-');
    final y = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final d = int.parse(parts[2]);
    final dt = DateTime(y, m, d);
    if (dt.year != y || dt.month != m || dt.day != d) {
      return 'Use valid yyyy-MM-dd date (e.g. 2026-12-04)';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_dateController.text.trim()) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() {
        _dateController.text = _formatIsoDate(picked);
      });
    }
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final existing = widget.existingWorkout;
    final activity = _activityController.text.trim();
    final minutes = int.parse(_minutesController.text.trim());
    final date = _dateController.text.trim();
    final note = _noteController.text.trim();

    final savedWorkout = existing != null
        ? existing.copyWith(
            activity: activity,
            minutes: minutes,
            date: date,
            intensity: _intensity,
            note: note,
          )
        : Workout(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            activity: activity,
            minutes: minutes,
            date: date,
            intensity: _intensity,
            note: note,
          );

    Navigator.pop(context, savedWorkout);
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
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Activity *',
                  hintText: 'e.g. Futsal, Evening jog',
                  border: OutlineInputBorder(),
                ),
                validator: _validateActivity,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _minutesController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Minutes *',
                  hintText: '1 to 600',
                  border: OutlineInputBorder(),
                ),
                validator: _validateMinutes,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dateController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Date (yyyy-MM-dd) *',
                  hintText: '2026-12-04',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    tooltip: 'Pick date',
                    onPressed: _pickDate,
                  ),
                ),
                validator: _validateDate,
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
