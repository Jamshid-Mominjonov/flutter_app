import '../../domain/entities/habit.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/habit_local_data_source.dart';
import '../models/habit_model.dart';

class HabitRepositoryImpl implements HabitRepository {
  const HabitRepositoryImpl(this._dataSource);

  final HabitLocalDataSource _dataSource;

  @override
  Future<List<Habit>> getHabits() async {
    final models = await _dataSource.readHabits();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> saveHabit(Habit habit) async {
    final models = await _dataSource.readHabits();
    final model = HabitModel.fromEntity(habit);
    final index = models.indexWhere((m) => m.id == habit.id);
    if (index == -1) {
      models.add(model);
    } else {
      models[index] = model;
    }
    await _dataSource.writeHabits(models);
  }

  @override
  Future<void> deleteHabit(String id) async {
    final models = await _dataSource.readHabits();
    models.removeWhere((m) => m.id == id);
    await _dataSource.writeHabits(models);
  }
}
