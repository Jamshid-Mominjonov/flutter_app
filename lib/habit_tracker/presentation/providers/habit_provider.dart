import 'package:flutter/foundation.dart';

import '../../core/day.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_stats.dart';
import '../../domain/usecases/add_habit.dart';
import '../../domain/usecases/calculate_stats.dart';
import '../../domain/usecases/delete_habit.dart';
import '../../domain/usecases/get_habits.dart';
import '../../domain/usecases/toggle_habit.dart';
import '../../domain/usecases/update_habit.dart';

class HabitProvider extends ChangeNotifier {
  HabitProvider({
    required GetHabits getHabits,
    required AddHabit addHabit,
    required UpdateHabit updateHabit,
    required DeleteHabit deleteHabit,
    required ToggleHabit toggleHabit,
    CalculateStats calculateStats = const CalculateStats(),
  }) : _getHabits = getHabits,
       _addHabit = addHabit,
       _updateHabit = updateHabit,
       _deleteHabit = deleteHabit,
       _toggleHabit = toggleHabit,
       _calculateStats = calculateStats;

  final GetHabits _getHabits;
  final AddHabit _addHabit;
  final UpdateHabit _updateHabit;
  final DeleteHabit _deleteHabit;
  final ToggleHabit _toggleHabit;
  final CalculateStats _calculateStats;

  List<Habit> _habits = [];
  bool _loading = true;
  String? _error;
  DateTime _selectedDay = dayOnly(DateTime.now());

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isLoading => _loading;

  String? get error => _error;

  DateTime get today => dayOnly(DateTime.now());

  DateTime get selectedDay => _selectedDay;

  bool get isTodaySelected => _selectedDay == today;

  List<Habit> get habitsOnSelectedDay =>
      _habits.where((habit) => habit.existsOn(_selectedDay)).toList();

  int get doneOnSelectedDay =>
      habitsOnSelectedDay.where((h) => h.isDoneOn(_selectedDay)).length;

  HabitStats get stats => _calculateStats(_habits, DateTime.now());

  Future<void> load() => _guard(() async {
    _habits = await _getHabits();
  });

  Future<void> add({
    required String name,
    required int iconIndex,
    required int colorIndex,
  }) => _guard(() async {
    final habit = await _addHabit(
      name: name,
      iconIndex: iconIndex,
      colorIndex: colorIndex,
    );
    _habits = [..._habits, habit];
  });

  Future<void> edit(
    Habit habit, {
    required String name,
    required int iconIndex,
    required int colorIndex,
  }) => _guard(() async {
    final updated = await _updateHabit(
      habit.copyWith(
        name: name.trim(),
        iconIndex: iconIndex,
        colorIndex: colorIndex,
      ),
    );
    _replace(updated);
  });

  Future<void> toggle(Habit habit) => _guard(() async {
    _replace(await _toggleHabit(habit, _selectedDay));
  });

  Future<void> delete(Habit habit) => _guard(() async {
    await _deleteHabit(habit.id);
    _habits = _habits.where((h) => h.id != habit.id).toList();
  });

  Future<void> restore(Habit habit) => _guard(() async {
    await _updateHabit(habit);
    _habits = [..._habits, habit]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  });

  void selectDay(DateTime day) {
    final target = dayOnly(day);
    if (target.isAfter(today)) return;
    _selectedDay = target;
    notifyListeners();
  }

  void _replace(Habit habit) {
    _habits = [
      for (final h in _habits) h.id == habit.id ? habit : h,
    ];
  }

  Future<void> _guard(Future<void> Function() action) async {
    _error = null;
    try {
      await action();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
