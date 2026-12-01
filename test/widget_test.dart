import 'package:fitlog_app/main.dart';
import 'package:fitlog_app/widgets/weekly_stats_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('List screen displays 5 dummy workouts and WeeklyStatsRow',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());

    expect(find.text('FitLog'), findsOneWidget);
    expect(find.byType(WeeklyStatsRow), findsOneWidget);
    expect(find.textContaining('This week:'), findsOneWidget);

    expect(find.text('Futsal'), findsOneWidget);
    expect(find.text('Gym — upper body'), findsOneWidget);
    expect(find.text('Evening jog'), findsOneWidget);
    expect(find.text('Badminton'), findsOneWidget);
    expect(find.text('Gym — legs'), findsOneWidget);
  });

  testWidgets('Tapping Futsal opens Detail screen and Edit opens Form pre-filled',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());

    await tester.tap(find.text('Futsal'));
    await tester.pumpAndSettle();

    expect(find.text('Workout Detail'), findsOneWidget);
    expect(find.text('with Mahallah Ali team'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Workout'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Futsal'), findsOneWidget);
  });

  testWidgets('Tapping + Log FAB opens Log Workout form', (tester) async {
    await tester.pumpWidget(const FitLogApp());

    await tester.tap(find.text('Log'));
    await tester.pumpAndSettle();

    expect(find.text('Log Workout'), findsOneWidget);
    expect(find.text('Save Workout'), findsOneWidget);
  });

  testWidgets('Tapping About icon opens About screen with WeeklyStatsRow & 4 credits',
      (tester) async {
    await tester.pumpWidget(const FitLogApp());

    await tester.tap(find.byTooltip('About FitLog'));
    await tester.pumpAndSettle();

    expect(find.text('About FitLog'), findsOneWidget);
    expect(find.byType(WeeklyStatsRow), findsOneWidget);

    // Scroll down to ensure all 4 team credits are built inside ListView.
    await tester.scrollUntilVisible(find.textContaining('2312867'), 200);
    expect(find.textContaining('2311655'), findsOneWidget);
    expect(find.textContaining('2317891'), findsOneWidget);
    expect(find.textContaining('2313415'), findsOneWidget);
    expect(find.textContaining('2312867'), findsOneWidget);
  });
}
