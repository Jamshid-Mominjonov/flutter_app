import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class AddHabit {
  const AddHabit(this._repository);

  final HabitRepository _repository;

  Future<Habit> call({
    required String name,
    required int iconIndex,
    required int colorIndex,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', "Odat nomi bo'sh bo'lmasin");
    }
    final now = DateTime.now();
    final habit = Habit(
      id: now.microsecondsSinceEpoch.toString(),
      name: trimmed,
      createdAt: now,
      iconIndex: iconIndex,
      colorIndex: colorIndex,
    );
    await _repository.saveHabit(habit);
    return habit;
  }
}
