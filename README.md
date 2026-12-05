# FitLog — Topic 21 · Fitness Log

**CSCI 4311 · Mobile Application Development (Section 2)**  
A Flutter workout tracker for logging futsal games, gym sets, and evening jogs in minutes, featuring an always-on rolling 7-day weekly total (`"This week: X min · Y sessions"`).

---

## How to Run

```bash
flutter pub get
flutter run
```

To run static analysis and automated widget tests:

```bash
flutter analyze
flutter test
```

> **Persistence check:** Stop the running app completely (not hot reload) and launch it again — added, edited, pinned, and deleted workouts survive via `shared_preferences`.

---

## Features Checklist

### Core Spec (All 7 Required Items)
- [x] **4 screens + navigation:** `WorkoutListScreen`, `WorkoutDetailScreen`, `WorkoutFormScreen`, and `AboutScreen` connected via `Navigator.push` / `Navigator.pop`.
- [x] **One model class (5+ fields):** `Workout` (`id`, `activity`, `minutes`, `date`, `intensity`, `note`, `isFavourite`) with `toJson` / `fromJson` and 5 official Topic 21 starter items.
- [x] **Full CRUD:** Create (Add form), Read (List + Detail), Update (Edit form), and Delete (with confirmation `AlertDialog`).
- [x] **Survives full restart:** Persisted locally in `WorkoutStorage` using `shared_preferences`.
- [x] **Search & filter as you type:** Live `TextField` search across activity, note, intensity, and date, paired with `ChoiceChip` intensity filters (`All`, `Light`, `Moderate`, `Hard`).
- [x] **Form validation:** Activity must be non-empty; minutes must be a whole number from `1` to `600`; date must be a valid ISO `"yyyy-MM-dd"` calendar date.
- [x] **One custom widget reused in 2 places:** `WeeklyStatsRow` reused on both `WorkoutListScreen` and `AboutScreen`.

### Topic 21 Weekly Twist
- [x] **Rolling 7-day total (`fold`):** Computes `weekAgo` (`today.subtract(Duration(days: 7))`) as `"yyyy-MM-dd"`, filters `w.date.compareTo(weekAgo) >= 0`, and sums minutes with `.fold(0, (s, w) => s + w.minutes)` inside `WeeklyStatsRow.build`.

### Chosen Menu Extensions (`members − 1 = 3`)
- [x] **E1 — Favourite / pin items + `"★ Fav"` filter:** Interactive star toggle on list tiles and the Detail AppBar, plus a `★ Fav` `FilterChip` on the list screen.
- [x] **E2 — Sort menu:** AppBar `PopupMenuButton` sorting workouts by **Newest first**, **Activity (A–Z)**, or **Longest duration**.
- [x] **E4 — Swipe to delete + Undo `SnackBar`:** `Dismissible` workout cards with an `UNDO` `SnackBarAction` that restores deleted workouts in both state and `shared_preferences`.

---

## Team Contribution Table

| Member Name | Matric No. | Built Screens, Features & Files |
| :--- | :--- | :--- |
| **Muhamad Aqil Hazmi bin Zahidi** | `2311655` | `Workout` model (`toJson`/`fromJson`/`copyWith`), 5 sample workouts (`lib/models/workout.dart`), `WorkoutStorage` (`lib/services/workout_storage.dart`), and **E1** star toggle + `★ Fav` filter. |
| **Nik Muhammad Aliff bin Nik Azman** | `2317891` | `WorkoutListScreen` (`lib/screens/workout_list_screen.dart`), newest-first cards with minutes ribbons, live search, intensity filter chips, and **E2** sort `PopupMenuButton`. |
| **Muhammad Azim bin Mustafa Khalil** | `2313415` | `WeeklyStatsRow` reusable widget with 7-day `fold` twist (`lib/widgets/weekly_stats_row.dart`) and `AboutScreen` credits (`lib/screens/about_screen.dart`). |
| **Muhammad Asim bin Hissham** | `2312867` | `WorkoutFormScreen` with validation & date picker (`lib/screens/workout_form_screen.dart`), `WorkoutDetailScreen` + Delete `AlertDialog` (`lib/screens/workout_detail_screen.dart`), and **E4** swipe-to-delete + Undo `SnackBar`. |

---

## Project Structure

```text
lib/
├── main.dart
├── models/
│   └── workout.dart
├── services/
│   └── workout_storage.dart
├── widgets/
│   └── weekly_stats_row.dart
└── screens/
    ├── workout_list_screen.dart
    ├── workout_detail_screen.dart
    ├── workout_form_screen.dart
    └── about_screen.dart
```
