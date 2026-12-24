import '../entities/habit.dart';

abstract interface class HabitRepository {
  Future<List<Habit>> getHabits();

  Future<void> saveHabit(Habit habit);

  Future<void> deleteHabit(String id);
}
