import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task/todo/task.dart';
import 'package:task/todo/todo_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Sorting, filtering and marking tasks as done', () async {
    final store = TaskStore();
    await store.load();
    final now = DateTime.now();
    store
      ..add(
        Task(
          id: '1',
          title: "Kitob o'qish",
          priority: Priority.low,
          deadline: now.add(const Duration(days: 1)),
        ),
      )
      ..add(
        Task(
          id: '2',
          title: 'Hisobot',
          priority: Priority.high,
          deadline: now.add(const Duration(days: 3)),
        ),
      )
      ..add(
        Task(
          id: '3',
          title: "To'lov",
          deadline: now.subtract(const Duration(hours: 1)),
        ),
      );

    expect(store.visible.map((t) => t.id), ['3', '1', '2']);
    store.setSort(TaskSort.priority);
    expect(store.visible.first.id, '2');
    expect(store.overdueCount, 1);

    store.toggle(store.visible.first);
    expect(store.doneCount, 1);
    expect(store.visible.last.id, '2');

    store.setFilter(TaskFilter.active);
    expect(store.visible.map((t) => t.id), isNot(contains('2')));
    store.setFilter(TaskFilter.done);
    expect(store.visible.map((t) => t.id), ['2']);
  });

  test('Tasks are saved and loaded again', () async {
    final first = TaskStore();
    await first.load();
    first.add(
      const Task(id: 'a', title: 'Saqlanadi', priority: Priority.high),
    );
    await Future<void>.delayed(Duration.zero);

    final second = TaskStore();
    await second.load();
    expect(second.total, 1);
    expect(second.visible.first.priority, Priority.high);
  });

  testWidgets('Adding a task from the UI', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();
    expect(find.text("Vazifalar yo'q"), findsOneWidget);

    await tester.tap(find.text('Yangi vazifa'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Flutter vazifa',
    );
    await tester.tap(find.text('Yuqori'));
    await tester.ensureVisible(find.text('Saqlash'));
    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();

    expect(find.text('Flutter vazifa'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('Bajarildi: 1 / 1'), findsOneWidget);
  });
}
