import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit_model.dart';

abstract interface class HabitLocalDataSource {
  Future<List<HabitModel>> readHabits();

  Future<void> writeHabits(List<HabitModel> habits);
}

class SharedPrefsHabitDataSource implements HabitLocalDataSource {
  const SharedPrefsHabitDataSource(this._prefs);

  static const key = 'habit_tracker_habits';

  final SharedPreferences _prefs;

  @override
  Future<List<HabitModel>> readHabits() async {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((e) => HabitModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> writeHabits(List<HabitModel> habits) async {
    final data = habits.map((habit) => habit.toJson()).toList();
    await _prefs.setString(key, jsonEncode(data));
  }
}
