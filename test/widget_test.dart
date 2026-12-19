import 'package:fitlog_app/main.dart';
import 'package:fitlog_app/models/workout.dart';
import 'package:fitlog_app/widgets/weekly_stats_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _isoDate(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Seeds 5 dummy workouts on first launch and displays WeeklyStatsRow',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    expect(find.text('FitLog'), findsOneWidget);
    expect(find.byType(WeeklyStatsRow), findsOneWidget);
    expect(find.textContaining('This week:'), findsOneWidget);

    expect(find.text('Futsal'), findsOneWidget);
    expect(find.text('Gym — upper body'), findsOneWidget);
    expect(find.text('Evening jog'), findsOneWidget);
    expect(find.text('Badminton'), findsOneWidget);
    expect(find.text('Gym — legs'), findsOneWidget);
  });

  testWidgets('Corrupted stored JSON falls back to seed instead of hanging',
      (tester) async {
    SharedPreferences.setMockInitialValues({'workouts': 'not valid json'});

    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Futsal'), findsOneWidget);
    expect(find.text('Gym — legs'), findsOneWidget);
  });

  testWidgets('Stored data with wrong field types falls back to seed',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'workouts': '[{"id": 1, "activity": "Old", "minutes": "sixty"}]',
    });

    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Old'), findsNothing);
    expect(find.text('Futsal'), findsOneWidget);
  });

  testWidgets('Live search as you type and intensity chips filter workouts',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'lake');
    await tester.pumpAndSettle();

    expect(find.text('Evening jog'), findsOneWidget);
    expect(find.text('Futsal'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Hard'));
    await tester.pumpAndSettle();

    expect(find.text('Futsal'), findsOneWidget);
    expect(find.text('Gym — legs'), findsOneWidget);
    expect(find.text('Evening jog'), findsNothing);
  });

  testWidgets('Form validation + Add workout updates twist and survives restart',
      (tester) async {
    final now = DateTime.now();
    final todayIso = _isoDate(now);
    final weekAgoIso = _isoDate(now.subtract(const Duration(days: 7)));
    final seedThisWeek = sampleWorkouts()
        .where((w) => w.date.compareTo(weekAgoIso) >= 0)
        .toList();
    final expectedMinutes =
        seedThisWeek.fold<int>(0, (s, w) => s + w.minutes) + 50;
    final expectedSessions = seedThisWeek.length + 1;
    final expectedLabel = expectedSessions == 1 ? 'session' : 'sessions';

    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log'));
    await tester.pumpAndSettle();

    // Invalid inputs: empty activity, invalid minutes, bad date format
    await tester.enterText(find.widgetWithText(TextFormField, 'Minutes *'), '0');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Date (yyyy-MM-dd) *'),
      '04-12-2026',
    );
    await tester.tap(find.text('Save Workout'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a workout activity'), findsOneWidget);
    expect(find.text('Enter a whole number between 1 and 300'), findsOneWidget);
    expect(
      find.text('Use valid yyyy-MM-dd date (e.g. 2026-12-04)'),
      findsOneWidget,
    );

    // Fix inputs and save
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Activity *'),
      'Swimming',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Minutes *'),
      '50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Date (yyyy-MM-dd) *'),
      todayIso,
    );
    await tester.tap(find.text('Save Workout'));
    await tester.pumpAndSettle();

    expect(find.text('Swimming'), findsOneWidget);
    expect(
      find.text(
        'This week: $expectedMinutes min · $expectedSessions $expectedLabel',
      ),
      findsOneWidget,
    );

    // Simulate full restart with fresh widget tree
    await tester.pumpWidget(FitLogApp(key: UniqueKey()));
    await tester.pumpAndSettle();

    expect(find.text('Swimming'), findsOneWidget);
    expect(
      find.text(
        'This week: $expectedMinutes min · $expectedSessions $expectedLabel',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Edit and Delete with confirm dialog persist across restart',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Futsal'));
    await tester.pumpAndSettle();
    expect(find.text('with Mahallah Ali team'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Activity *'),
      'Futsal Match',
    );
    await tester.tap(find.text('Save Workout'));
    await tester.pumpAndSettle();

    expect(find.text('Futsal Match'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete workout?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Futsal Match'), findsNothing);

    await tester.pumpWidget(FitLogApp(key: UniqueKey()));
    await tester.pumpAndSettle();

    expect(find.text('Futsal Match'), findsNothing);
    expect(find.text('Futsal'), findsNothing);
    expect(find.text('Evening jog'), findsOneWidget);
  });

  testWidgets('E1: Star toggle pins workout and ★ Fav chip filters favourites',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    // Pin Evening jog (3rd item in newest-first order: Futsal, Gym upper, Evening jog)
    final jogTile = find.ancestor(
      of: find.text('Evening jog'),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(of: jogTile, matching: find.byType(IconButton)),
    );
    await tester.pumpAndSettle();

    // Enable ★ Fav filter
    await tester.tap(find.widgetWithText(FilterChip, 'Fav'));
    await tester.pumpAndSettle();

    expect(find.text('Futsal'), findsOneWidget);
    expect(find.text('Evening jog'), findsOneWidget);
    expect(find.text('Badminton'), findsNothing);

    // Verify favourite toggle persists across restart
    await tester.pumpWidget(FitLogApp(key: UniqueKey()));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Fav'));
    await tester.pumpAndSettle();

    expect(find.text('Futsal'), findsOneWidget);
    expect(find.text('Evening jog'), findsOneWidget);
    expect(find.text('Badminton'), findsNothing);
  });

  testWidgets('E2: Sort menu reorders workouts by Activity (A–Z) and Longest',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    // Sort by Activity (A–Z) -> Badminton appears before Futsal
    await tester.tap(find.byTooltip('Sort workouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activity (A–Z)'));
    await tester.pumpAndSettle();

    final tilesAZ = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect((tilesAZ.first.title as Text).data, 'Badminton');

    // Sort by Longest duration -> Badminton (90 min) is first, Futsal (60 min) second
    await tester.tap(find.byTooltip('Sort workouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Longest duration'));
    await tester.pumpAndSettle();

    final tilesLongest =
        tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect((tilesLongest.first.title as Text).data, 'Badminton');
    expect((tilesLongest[1].title as Text).data, 'Futsal');
  });

  testWidgets('E4: Swipe to delete removes item and Undo SnackBar restores it',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    await tester.drag(find.text('Evening jog'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Evening jog'), findsNothing);
    expect(find.text('UNDO'), findsOneWidget);

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(find.text('Evening jog'), findsOneWidget);

    // Confirm restored item persisted across restart
    await tester.pumpWidget(FitLogApp(key: UniqueKey()));
    await tester.pumpAndSettle();

    expect(find.text('Evening jog'), findsOneWidget);
  });

  testWidgets('About screen reuses WeeklyStatsRow and shows all 4 team members',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('About FitLog'));
    await tester.pumpAndSettle();

    expect(find.text('About FitLog'), findsOneWidget);
    expect(find.byType(WeeklyStatsRow), findsOneWidget);

    await tester.scrollUntilVisible(find.textContaining('2312867'), 200);
    expect(find.textContaining('2311655'), findsOneWidget);
    expect(find.textContaining('2317891'), findsOneWidget);
    expect(find.textContaining('2313415'), findsOneWidget);
    expect(find.textContaining('2312867'), findsOneWidget);
    expect(find.text('All-Time Summary'), findsOneWidget);
  });

  testWidgets('WeeklyStatsRow excludes workouts older than 7 days and computes average',
      (tester) async {
    final workouts = [
      const Workout(
        id: 'a',
        activity: 'Futsal',
        minutes: 60,
        date: '2026-12-10',
        intensity: 'Hard',
        note: '',
      ),
      const Workout(
        id: 'b',
        activity: 'Jog',
        minutes: 30,
        date: '2026-12-03', // exactly 7 days ago -> included
        intensity: 'Light',
        note: '',
      ),
      const Workout(
        id: 'c',
        activity: 'Old Swim',
        minutes: 90,
        date: '2026-12-02', // 8 days ago -> excluded
        intensity: 'Moderate',
        note: '',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeeklyStatsRow(
            workouts: workouts,
            referenceDate: DateTime(2026, 12, 10),
          ),
        ),
      ),
    );

    expect(find.text('This week: 90 min · 2 sessions'), findsOneWidget);
    expect(find.text('Avg 45 min/session · Goal 150 min'), findsOneWidget);
  });

  testWidgets('WeeklyStatsRow handles empty and single-session labels',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeeklyStatsRow(
            workouts: const [],
            referenceDate: DateTime(2026, 12, 10),
          ),
        ),
      ),
    );

    expect(find.text('This week: 0 min · 0 sessions'), findsOneWidget);
    expect(find.text('No workouts logged in the last 7 days'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeeklyStatsRow(
            workouts: const [
              Workout(
                id: 'solo',
                activity: 'Jog',
                minutes: 40,
                date: '2026-12-10',
                intensity: 'Light',
                note: '',
              ),
            ],
            referenceDate: DateTime(2026, 12, 10),
          ),
        ),
      ),
    );

    expect(find.text('This week: 40 min · 1 session'), findsOneWidget);
    expect(find.text('Avg 40 min/session · Goal 150 min'), findsOneWidget);
  });
}
