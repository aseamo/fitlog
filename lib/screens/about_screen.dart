import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../widgets/weekly_stats_row.dart';

/// Screen 4: About / Profile screen reusing WeeklyStatsRow and crediting the team.
class AboutScreen extends StatelessWidget {
  final List<Workout> workouts;

  const AboutScreen({super.key, required this.workouts});

  static const List<
    ({String name, String matric, String role, String initials})
  >
  _members = [
    (
      name: 'Muhamad Aqil Hazmi bin Zahidi',
      matric: '2311655',
      role: 'Model, Storage, Sample Data & E1',
      initials: 'AQ',
    ),
    (
      name: 'Nik Muhammad Aliff bin Nik Azman',
      matric: '2317891',
      role: 'List Screen, Search/Filter & E2',
      initials: 'NA',
    ),
    (
      name: 'Muhammad Azim bin Mustafa Khalil',
      matric: '2313415',
      role: 'WeeklyStatsRow Widget & About Screen',
      initials: 'AZ',
    ),
    (
      name: 'Muhammad Asim bin Hissham',
      matric: '2312867',
      role: 'Form, Detail, Delete Dialog & E4',
      initials: 'AS',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About FitLog')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WeeklyStatsRow(workouts: workouts),
          const SizedBox(height: 12),
          _buildAllTimeStatsCard(context),
          const SizedBox(height: 12),
          _buildAppInfoCard(context),
          const SizedBox(height: 12),
          _buildTeamCreditsCard(context),
        ],
      ),
    );
  }

  Widget _buildAllTimeStatsCard(BuildContext context) {
    final totalSessions = workouts.length;
    final totalMinutes = workouts.fold<int>(0, (sum, w) => sum + w.minutes);
    final favCount = workouts.where((w) => w.isFavourite).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'All-Time Summary',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statColumn(context, '$totalSessions', 'Sessions'),
                ),
                Expanded(
                  child: _statColumn(context, '$totalMinutes min', 'Total Time'),
                ),
                Expanded(
                  child: _statColumn(context, '$favCount', 'Favourites'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statColumn(BuildContext context, String value, String label) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
              ),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildAppInfoCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FitLog v1.0',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            const Text(
              'CSCI 4311 · Mobile Application Development (Section 2)\nTopic 21 · Fitness Log',
            ),
            const SizedBox(height: 8),
            const Text(
              'Logs every futsal game, gym set, and evening jog in minutes '
              'with a rolling 7-day weekly total, full CRUD, live search '
              'and filters, favourite pinning, sorting, swipe-to-delete '
              'undo, and persistent local storage.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamCreditsCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Team Credits',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            ..._members.map(
              (m) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: colorScheme.secondaryContainer,
                  child: Text(
                    m.initials,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
                title: Text(
                  '${m.name} (${m.matric})',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(m.role),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
