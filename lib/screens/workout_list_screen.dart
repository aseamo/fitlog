import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../services/workout_storage.dart';
import '../widgets/weekly_stats_row.dart';
import 'about_screen.dart';
import 'workout_detail_screen.dart';
import 'workout_form_screen.dart';

/// Sort options for Extension E2 (Sort menu).
enum WorkoutSort { newest, activityAZ, longest }

/// Screen 1: Main workout list with CRUD, live search/filters, weekly twist, and E1/E2/E4.
class WorkoutListScreen extends StatefulWidget {
  const WorkoutListScreen({super.key});

  @override
  State<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends State<WorkoutListScreen> {
  final WorkoutStorage _storage = WorkoutStorage();
  final TextEditingController _searchController = TextEditingController();

  List<Workout> _workouts = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedIntensity = 'All';
  bool _favouritesOnly = false;
  WorkoutSort _sortOrder = WorkoutSort.newest;

  static const List<String> _intensities = [
    'All',
    'Light',
    'Moderate',
    'Hard',
  ];

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWorkouts() async {
    final loaded = await _storage.load();
    if (!mounted) return;
    setState(() {
      _workouts = loaded;
      _isLoading = false;
    });
  }

  Future<void> _addWorkout(Workout workout) async {
    final updatedList = List<Workout>.from(_workouts)..add(workout);
    setState(() => _workouts = updatedList);
    await _storage.save(_workouts);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged "${workout.activity}"')),
    );
  }

  Future<void> _updateWorkout(Workout updated) async {
    final updatedList = _workouts
        .map((w) => w.id == updated.id ? updated : w)
        .toList();
    setState(() => _workouts = updatedList);
    await _storage.save(_workouts);
  }

  Future<void> _toggleFavourite(Workout target) async {
    await _updateWorkout(target.toggleFavourite());
  }

  Future<void> _deleteWorkout(Workout target) async {
    final updatedList = _workouts.where((w) => w.id != target.id).toList();
    setState(() => _workouts = updatedList);
    await _storage.save(_workouts);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${target.activity}"')),
    );
  }

  /// Extension E4: Swipe to delete + Undo SnackBar restoring state and storage.
  Future<void> _swipeDeleteWithUndo(Workout target) async {
    final updatedList = _workouts.where((w) => w.id != target.id).toList();
    setState(() => _workouts = updatedList);
    await _storage.save(_workouts);
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${target.activity}"'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            if (!mounted) return;
            final restored = List<Workout>.from(_workouts);
            if (!restored.any((w) => w.id == target.id)) {
              restored.add(target);
            }
            setState(() => _workouts = restored);
            await _storage.save(_workouts);
          },
        ),
      ),
    );
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedIntensity = 'All';
      _favouritesOnly = false;
    });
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

  /// Compares IDs numerically so a timestamp ID like "1765000000000" is
  /// treated as newer than the seed IDs "1".."5". A plain String.compareTo
  /// would rank "5" above "1765..." because it compares character by character.
  int _compareIdsNewestFirst(Workout a, Workout b) {
    final idA = int.tryParse(a.id);
    final idB = int.tryParse(b.id);
    if (idA != null && idB != null) return idB.compareTo(idA);
    return b.id.compareTo(a.id);
  }

  /// Applies Fav filter, intensity chip and search text, then the E2 sort.
  List<Workout> _filteredAndSortedWorkouts() {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _workouts.where((w) {
      if (_favouritesOnly && !w.isFavourite) {
        return false;
      }
      if (_selectedIntensity != 'All' && w.intensity != _selectedIntensity) {
        return false;
      }
      if (query.isEmpty) return true;
      return w.activity.toLowerCase().contains(query) ||
          w.note.toLowerCase().contains(query) ||
          w.intensity.toLowerCase().contains(query) ||
          w.date.toLowerCase().contains(query);
    }).toList();

    filtered.sort((a, b) {
      switch (_sortOrder) {
        case WorkoutSort.newest:
          // ISO dates sort correctly as strings; ties fall back to the
          // most recently created entry.
          final byDate = b.date.compareTo(a.date);
          return byDate != 0 ? byDate : _compareIdsNewestFirst(a, b);
        case WorkoutSort.activityAZ:
          final byName =
              a.activity.toLowerCase().compareTo(b.activity.toLowerCase());
          return byName != 0 ? byName : b.date.compareTo(a.date);
        case WorkoutSort.longest:
          final byMin = b.minutes.compareTo(a.minutes);
          return byMin != 0 ? byMin : b.date.compareTo(a.date);
      }
    });

    return filtered;
  }

  /// Human-readable labels for each sort option (Extension E2).
  static const Map<WorkoutSort, String> _sortLabels = {
    WorkoutSort.newest: 'Newest first',
    WorkoutSort.activityAZ: 'Activity (A\u2013Z)',
    WorkoutSort.longest: 'Longest duration',
  };

  /// AppBar sort menu (Extension E2). A tick marks the active option.
  Widget _buildSortMenu() {
    return PopupMenuButton<WorkoutSort>(
      icon: const Icon(Icons.sort),
      tooltip: 'Sort workouts',
      initialValue: _sortOrder,
      onSelected: (selected) {
        setState(() => _sortOrder = selected);
      },
      itemBuilder: (context) => WorkoutSort.values.map((option) {
        final isSelected = option == _sortOrder;
        return PopupMenuItem<WorkoutSort>(
          value: option,
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: isSelected ? const Icon(Icons.check, size: 18) : null,
              ),
              Text(_sortLabels[option]!),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyMessage() {
    if (_workouts.isEmpty) {
      return const Center(
        child: Text(
          'No workouts logged yet.\nTap + Log to add your first session.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'No workouts match your search/filter.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _resetFilters,
            child: const Text('Reset filters'),
          ),
        ],
      ),
    );
  }

  /// Live search box: every keystroke rebuilds the filtered list.
  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search activity, note or date...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        isDense: true,
      ),
      onChanged: (value) {
        setState(() => _searchQuery = value);
      },
    );
  }

  /// True when any search text, intensity chip or Fav filter is active.
  bool get _hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedIntensity != 'All' ||
      _favouritesOnly;

  /// "Showing X of Y workouts" line, only shown while filtering.
  Widget _buildResultCount(int visibleCount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            'Showing $visibleCount of ${_workouts.length} workouts',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Spacer(),
          TextButton(
            onPressed: _resetFilters,
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  /// Intensity choice chips (All/Light/Moderate/Hard) plus the E1 Fav chip.
  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ..._intensities.map((level) {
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
          }),
          FilterChip(
            avatar: Icon(
              Icons.star,
              size: 18,
              color: Colors.amber.shade700,
            ),
            label: const Text('Fav'),
            selected: _favouritesOnly,
            onSelected: (selected) {
              setState(() => _favouritesOnly = selected);
            },
          ),
        ],
      ),
    );
  }

  /// Red background revealed while swiping a tile left (Extension E4).
  Widget _buildSwipeBackground() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.red.shade700,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerRight,
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_outline, color: Colors.white),
          SizedBox(width: 6),
          Text(
            'Delete',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  /// Small coloured pill showing the workout's intensity.
  Widget _buildIntensityBadge(String intensity) {
    final badgeColor = _intensityColor(intensity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        intensity,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: badgeColor,
        ),
      ),
    );
  }

  /// Minutes ribbon on the right side of each tile.
  Widget _buildMinutesRibbon(int minutes) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        '$minutes min',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: colors.onSecondaryContainer,
        ),
      ),
    );
  }

  /// Opens the Detail screen for [workout] (tap on a tile).
  void _openDetail(Workout workout) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(
          workout: workout,
          onUpdated: _updateWorkout,
          onDeleted: _deleteWorkout,
        ),
      ),
    );
  }

  /// One swipeable workout tile: star toggle, title, date + intensity badge,
  /// and the minutes ribbon.
  Widget _buildWorkoutTile(Workout workout) {
    return Dismissible(
      key: ValueKey(workout.id),
      direction: DismissDirection.endToStart,
      background: _buildSwipeBackground(),
      onDismissed: (_) => _swipeDeleteWithUndo(workout),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: IconButton(
            icon: Icon(
              workout.isFavourite ? Icons.star : Icons.star_border,
              color: workout.isFavourite ? Colors.amber.shade700 : null,
            ),
            tooltip:
                workout.isFavourite ? 'Unpin favourite' : 'Pin as favourite',
            onPressed: () => _toggleFavourite(workout),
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
                _buildIntensityBadge(workout.intensity),
              ],
            ),
          ),
          trailing: _buildMinutesRibbon(workout.minutes),
          onTap: () => _openDetail(workout),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleWorkouts = _filteredAndSortedWorkouts();

    return Scaffold(
      appBar: AppBar(
        title: const Text('FitLog'),
        actions: [
          _buildSortMenu(),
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchField(),
                  const SizedBox(height: 10),
                  WeeklyStatsRow(workouts: _workouts),
                  const SizedBox(height: 10),
                  _buildFilterChips(),
                  const SizedBox(height: 8),
                  if (_hasActiveFilters && visibleWorkouts.isNotEmpty)
                    _buildResultCount(visibleWorkouts.length),
                  Expanded(
                    child: visibleWorkouts.isEmpty
                        ? _buildEmptyMessage()
                        : ListView.builder(
                            itemCount: visibleWorkouts.length,
                            itemBuilder: (context, index) =>
                                _buildWorkoutTile(visibleWorkouts[index]),
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push<Workout>(
            context,
            MaterialPageRoute(builder: (_) => const WorkoutFormScreen()),
          );
          if (created != null) {
            await _addWorkout(created);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Log'),
      ),
    );
  }
}
