/// Data model for a single logged workout session in FitLog (Topic 21).
class Workout {
  final String id;
  final String activity;
  final int minutes;
  final String date; // ISO "yyyy-MM-dd" so String.compareTo() sorts accurately
  final String intensity; // "Light", "Moderate", or "Hard"
  final String note;
  final bool isFavourite;

  const Workout({
    required this.id,
    required this.activity,
    required this.minutes,
    required this.date,
    required this.intensity,
    required this.note,
    this.isFavourite = false,
  });

  /// Returns a copy of this workout with updated fields.
  Workout copyWith({
    String? id,
    String? activity,
    int? minutes,
    String? date,
    String? intensity,
    String? note,
    bool? isFavourite,
  }) {
    return Workout(
      id: id ?? this.id,
      activity: activity ?? this.activity,
      minutes: minutes ?? this.minutes,
      date: date ?? this.date,
      intensity: intensity ?? this.intensity,
      note: note ?? this.note,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }

  /// Extension E1: returns a copy with the favourite (pinned) flag flipped.
  Workout toggleFavourite() => copyWith(isFavourite: !isFavourite);

  /// Converts this workout into a JSON map for shared_preferences.
  Map<String, dynamic> toJson() => {
        'id': id,
        'activity': activity,
        'minutes': minutes,
        'date': date,
        'intensity': intensity,
        'note': note,
        'isFavourite': isFavourite,
      };

  /// Reconstructs a Workout from a decoded JSON map.
  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
        id: json['id'] as String,
        activity: json['activity'] as String,
        minutes: (json['minutes'] as num).toInt(),
        date: json['date'] as String,
        intensity: json['intensity'] as String,
        note: (json['note'] as String?) ?? '',
        isFavourite: (json['isFavourite'] as bool?) ?? false,
      );
}

/// Official 5 Topic 21 sample workouts seeded on first launch.
List<Workout> sampleWorkouts() => const [
      Workout(
        id: '1',
        activity: 'Futsal',
        minutes: 60,
        date: '2026-12-04',
        intensity: 'Hard',
        note: 'with Mahallah Ali team',
        isFavourite: true,
      ),
      Workout(
        id: '2',
        activity: 'Gym — upper body',
        minutes: 45,
        date: '2026-12-03',
        intensity: 'Moderate',
        note: 'chest + back',
      ),
      Workout(
        id: '3',
        activity: 'Evening jog',
        minutes: 30,
        date: '2026-12-02',
        intensity: 'Light',
        note: 'lake loop',
      ),
      Workout(
        id: '4',
        activity: 'Badminton',
        minutes: 90,
        date: '2026-11-30',
        intensity: 'Moderate',
        note: 'doubles with roommate',
      ),
      Workout(
        id: '5',
        activity: 'Gym — legs',
        minutes: 40,
        date: '2026-11-29',
        intensity: 'Hard',
        note: 'squats day',
      ),
    ];
