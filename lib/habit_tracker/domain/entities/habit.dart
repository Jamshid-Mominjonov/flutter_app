import '../../core/day.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.createdAt,
    this.iconIndex = 0,
    this.colorIndex = 0,
    Set<DateTime> completedDays = const {},
  }) : completedDays = Set.unmodifiable(completedDays.map(dayOnly));

  final String id;
  final String name;
  final DateTime createdAt;
  final int iconIndex;
  final int colorIndex;
  final Set<DateTime> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dayOnly(day));

  bool existsOn(DateTime day) => !dayOnly(createdAt).isAfter(dayOnly(day));

  Habit toggle(DateTime day) {
    final target = dayOnly(day);
    final days = {...completedDays};
    if (!days.remove(target)) days.add(target);
    return copyWith(completedDays: days);
  }

  int currentStreak(DateTime today) {
    var day = dayOnly(today);
    if (!isDoneOn(day)) day = addDays(day, -1);
    var streak = 0;
    while (isDoneOn(day)) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  int get bestStreak {
    final days = completedDays.toList()..sort();
    var best = 0;
    var current = 0;
    DateTime? previous;
    for (final day in days) {
      current = previous != null && addDays(previous, 1) == day
          ? current + 1
          : 1;
      if (current > best) best = current;
      previous = day;
    }
    return best;
  }

  double completionRate(DateTime today, {int days = 30}) {
    var possible = 0;
    var done = 0;
    for (var i = 0; i < days; i++) {
      final day = addDays(dayOnly(today), -i);
      if (!existsOn(day)) break;
      possible++;
      if (isDoneOn(day)) done++;
    }
    return possible == 0 ? 0 : done / possible;
  }

  Habit copyWith({
    String? name,
    int? iconIndex,
    int? colorIndex,
    Set<DateTime>? completedDays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      iconIndex: iconIndex ?? this.iconIndex,
      colorIndex: colorIndex ?? this.colorIndex,
      completedDays: completedDays ?? this.completedDays,
    );
  }
}
