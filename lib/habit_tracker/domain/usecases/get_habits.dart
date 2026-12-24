import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class GetHabits {
  const GetHabits(this._repository);

  final HabitRepository _repository;

  Future<List<Habit>> call() async {
    final habits = await _repository.getHabits();
    return habits..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }
}
