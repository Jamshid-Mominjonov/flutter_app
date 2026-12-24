import 'package:shared_preferences/shared_preferences.dart';

import 'data/datasources/habit_local_data_source.dart';
import 'data/repositories/habit_repository_impl.dart';
import 'domain/usecases/add_habit.dart';
import 'domain/usecases/delete_habit.dart';
import 'domain/usecases/get_habits.dart';
import 'domain/usecases/toggle_habit.dart';
import 'domain/usecases/update_habit.dart';
import 'presentation/providers/habit_provider.dart';

HabitProvider createHabitProvider(SharedPreferences prefs) {
  final repository = HabitRepositoryImpl(SharedPrefsHabitDataSource(prefs));
  return HabitProvider(
    getHabits: GetHabits(repository),
    addHabit: AddHabit(repository),
    updateHabit: UpdateHabit(repository),
    deleteHabit: DeleteHabit(repository),
    toggleHabit: ToggleHabit(repository),
  );
}
