import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task/habit_tracker/core/day.dart';
import 'package:task/habit_tracker/domain/entities/habit.dart';
import 'package:task/habit_tracker/domain/usecases/calculate_stats.dart';
import 'package:task/habit_tracker/injection.dart';
import 'package:task/habit_tracker/main.dart';

void main() {
  final today = dayOnly(DateTime.now());

  group('Habit entity', () {
    test('Streaks are counted correctly', () {
      final habit = Habit(
        id: '1',
        name: 'Suv',
        createdAt: addDays(today, -10),
        completedDays: {
          today,
          addDays(today, -1),
          addDays(today, -2),
          addDays(today, -5),
          addDays(today, -6),
          addDays(today, -7),
          addDays(today, -8),
        },
      );
      expect(habit.currentStreak(today), 3);
      expect(habit.bestStreak, 4);
      expect(habit.toggle(today).currentStreak(today), 0);
    });
  });

  group('CalculateStats', () {
    test('Today and weekly progress', () {
      final habits = [
        Habit(
          id: '1',
          name: 'Kitob',
          createdAt: addDays(today, -7),
          completedDays: {today, addDays(today, -1)},
        ),
        Habit(id: '2', name: 'Sport', createdAt: today),
      ];
      final stats = const CalculateStats()(habits, DateTime.now());
      expect(stats.today.done, 1);
      expect(stats.today.total, 2);
      expect(stats.week.length, 7);
      expect(stats.week[5].total, 1);
      expect(stats.week[5].done, 1);
      expect(stats.weekRate, closeTo(2 / 8, 0.001));
    });
  });

  group('HabitProvider + SharedPreferences', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('Habits are saved and loaded again', () async {
      final prefs = await SharedPreferences.getInstance();
      final provider = createHabitProvider(prefs);
      await provider.load();
      await provider.add(name: 'Yugurish', iconIndex: 1, colorIndex: 2);
      await provider.toggle(provider.habits.first);
      expect(provider.doneOnSelectedDay, 1);

      final again = createHabitProvider(prefs);
      await again.load();
      expect(again.habits.single.name, 'Yugurish');
      expect(again.habits.single.isDoneOn(today), isTrue);
      expect(again.stats.today.rate, 1);
    });
  });

  testWidgets('Adding and marking a habit from the UI', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(HabitTrackerApp(prefs: prefs));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yangi odat'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), "Kitob o'qish");
    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();

    expect(find.text("Kitob o'qish"), findsOneWidget);
    expect(find.text('Bajarildi: 0 / 1'), findsOneWidget);
    await tester.tap(find.text("Kitob o'qish"));
    await tester.pumpAndSettle();
    expect(find.text('Bajarildi: 1 / 1'), findsOneWidget);

    await tester.tap(find.text('Statistika').last);
    await tester.pumpAndSettle();
    expect(find.text('Eng uzun seriya'), findsOneWidget);
  });
}
