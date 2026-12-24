import '../../core/day.dart';
import '../../domain/entities/habit.dart';

class HabitModel {
  const HabitModel({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.iconIndex,
    required this.colorIndex,
    required this.completedDays,
  });

  final String id;
  final String name;
  final String createdAt;
  final int iconIndex;
  final int colorIndex;
  final List<String> completedDays;

  factory HabitModel.fromEntity(Habit habit) {
    final days = habit.completedDays.map(dayKey).toList()..sort();
    return HabitModel(
      id: habit.id,
      name: habit.name,
      createdAt: habit.createdAt.toIso8601String(),
      iconIndex: habit.iconIndex,
      colorIndex: habit.colorIndex,
      completedDays: days,
    );
  }

  Habit toEntity() => Habit(
    id: id,
    name: name,
    createdAt: DateTime.parse(createdAt),
    iconIndex: iconIndex,
    colorIndex: colorIndex,
    completedDays: completedDays.map(parseDayKey).toSet(),
  );

  factory HabitModel.fromJson(Map<String, dynamic> json) => HabitModel(
    id: json['id'] as String,
    name: json['name'] as String,
    createdAt: json['createdAt'] as String,
    iconIndex: json['iconIndex'] as int? ?? 0,
    colorIndex: json['colorIndex'] as int? ?? 0,
    completedDays: (json['completedDays'] as List<dynamic>? ?? [])
        .cast<String>(),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'createdAt': createdAt,
    'iconIndex': iconIndex,
    'colorIndex': colorIndex,
    'completedDays': completedDays,
  };
}
