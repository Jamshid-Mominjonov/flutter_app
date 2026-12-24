import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/day.dart';
import '../../domain/entities/habit.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/habit_style.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  Future<void> _onAction(
    BuildContext context,
    Habit habit,
    HabitAction action,
  ) async {
    final provider = context.read<HabitProvider>();
    if (action == HabitAction.edit) {
      await showHabitForm(context, habit);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    await provider.delete(habit);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text("\"${habit.name}\" o'chirildi"),
          action: SnackBarAction(
            label: 'Qaytarish',
            onPressed: () => provider.restore(habit),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final day = provider.selectedDay;
    final habits = provider.habitsOnSelectedDay;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        if (provider.error != null)
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(provider.error!),
            ),
          ),
        _DayHeader(
          title: provider.isTodaySelected ? 'Bugun' : formatDay(day),
          done: provider.doneOnSelectedDay,
          total: habits.length,
        ),
        const SizedBox(height: 12),
        const _WeekStrip(),
        const SizedBox(height: 16),
        if (habits.isEmpty)
          const _EmptyState()
        else
          for (final habit in habits) ...[
            HabitCard(
              key: ValueKey(habit.id),
              habit: habit,
              day: day,
              streak: habit.currentStreak(provider.today),
              onToggle: () => provider.toggle(habit),
              onAction: (action) => _onAction(context, habit, action),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.title,
    required this.done,
    required this.total,
  });

  final String title;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rate = total == 0 ? 0.0 : done / total;
    final message = total == 0
        ? "Birinchi odatingizni qo'shing"
        : done == total
        ? 'Barcha odatlar bajarildi!'
        : '${total - done} ta odat qoldi';
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: rate,
                    strokeWidth: 8,
                    backgroundColor: theme.colorScheme.surface,
                  ),
                  Center(
                    child: Text(
                      percent(rate),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('Bajarildi: $done / $total'),
                  Text(message, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final theme = Theme.of(context);
    final today = provider.today;
    final week = provider.stats.week;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final day = addDays(today, i - 6);
                final selected = day == provider.selectedDay;
                final rate = week[i].rate;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => provider.selectDay(day),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? theme.colorScheme.primary : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          weekdayName(day),
                          style: TextStyle(
                            fontSize: 12,
                            color: selected
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.outline,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 30,
                          height: 30,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: rate,
                                strokeWidth: 3,
                                color: selected
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.primary,
                                backgroundColor: selected
                                    ? theme.colorScheme.onPrimary.withValues(
                                        alpha: 0.3,
                                      )
                                    : theme.colorScheme.surfaceContainerHighest,
                              ),
                              Center(
                                child: Text(
                                  '${day.day}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: selected
                                        ? theme.colorScheme.onPrimary
                                        : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outline;
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Icon(Icons.eco_outlined, size: 64, color: color),
          const SizedBox(height: 12),
          Text(
            "Bu kun uchun odatlar yo'q",
            style: TextStyle(color: color, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
