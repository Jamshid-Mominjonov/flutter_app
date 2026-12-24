import '../../core/day.dart';
import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class ToggleHabit {
  const ToggleHabit(this._repository);

  final HabitRepository _repository;

  Future<Habit> call(Habit habit, DateTime day) async {
    if (dayOnly(day).isAfter(dayOnly(DateTime.now()))) return habit;
    final updated = habit.toggle(day);
    await _repository.saveHabit(updated);
    return updated;
  }
}
