import '../../core/day.dart';
import '../entities/habit.dart';
import '../entities/habit_stats.dart';

class CalculateStats {
  const CalculateStats();

  HabitStats call(List<Habit> habits, DateTime now) {
    final today = dayOnly(now);
    DayProgress progressOn(DateTime day) {
      final existing = habits.where((h) => h.existsOn(day));
      return DayProgress(
        day: day,
        done: existing.where((h) => h.isDoneOn(day)).length,
        total: existing.length,
      );
    }

    final week = [
      for (var i = 6; i >= 0; i--) progressOn(addDays(today, -i)),
    ];
    final summaries = [
      for (final habit in habits)
        HabitSummary(
          habit: habit,
          currentStreak: habit.currentStreak(today),
          bestStreak: habit.bestStreak,
          monthRate: habit.completionRate(today),
        ),
    ];
    return HabitStats(today: week.last, week: week, summaries: summaries);
  }
}
