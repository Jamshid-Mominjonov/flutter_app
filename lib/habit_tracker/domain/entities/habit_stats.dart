import 'habit.dart';

class DayProgress {
  const DayProgress({required this.day, required this.done, required this.total});

  final DateTime day;
  final int done;
  final int total;

  double get rate => total == 0 ? 0 : done / total;
}

class HabitSummary {
  const HabitSummary({
    required this.habit,
    required this.currentStreak,
    required this.bestStreak,
    required this.monthRate,
  });

  final Habit habit;
  final int currentStreak;
  final int bestStreak;
  final double monthRate;
}

class HabitStats {
  const HabitStats({
    required this.today,
    required this.week,
    required this.summaries,
  });

  final DayProgress today;
  final List<DayProgress> week;
  final List<HabitSummary> summaries;

  double get weekRate {
    final total = week.fold(0, (sum, day) => sum + day.total);
    final done = week.fold(0, (sum, day) => sum + day.done);
    return total == 0 ? 0 : done / total;
  }

  int get bestStreak => summaries.fold(
    0,
    (best, s) => s.bestStreak > best ? s.bestStreak : best,
  );

  int get totalCompletions => summaries.fold(
    0,
    (sum, s) => sum + s.habit.completedDays.length,
  );
}
