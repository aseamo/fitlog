import 'package:flutter/material.dart';
import 'screens/workout_list_screen.dart';

void main() {
  runApp(const FitLogApp());
}

/// Root widget for FitLog (CSCI 4311 Topic 21 · Fitness Log).
class FitLogApp extends StatelessWidget {
  const FitLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A8A)),
        useMaterial3: true,
      ),
      home: const WorkoutListScreen(),
    );
  }
}
