import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class UpdateHabit {
  const UpdateHabit(this._repository);

  final HabitRepository _repository;

  Future<Habit> call(Habit habit) async {
    await _repository.saveHabit(habit);
    return habit;
  }
}
