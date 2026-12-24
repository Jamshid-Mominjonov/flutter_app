import 'package:flutter/material.dart';

import '../../domain/entities/habit.dart';
import 'habit_style.dart';

enum HabitAction { edit, delete }

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.day,
    required this.streak,
    required this.onToggle,
    required this.onAction,
  });

  final Habit habit;
  final DateTime day;
  final int streak;
  final VoidCallback onToggle;
  final ValueChanged<HabitAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = habitColor(habit.colorIndex);
    final done = habit.isDoneOn(day);
    return Card(
      margin: EdgeInsets.zero,
      color: done ? color.withValues(alpha: 0.12) : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.18),
                foregroundColor: color,
                child: Icon(habitIcon(habit.iconIndex)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          size: 16,
                          color: streak > 0 ? Colors.deepOrange : Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          streak > 0 ? '$streak kun ketma-ket' : 'Seriya yo\'q',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  done ? Icons.check_circle : Icons.radio_button_unchecked,
                  key: ValueKey(done),
                  size: 32,
                  color: done ? color : theme.colorScheme.outline,
                ),
              ),
              PopupMenuButton<HabitAction>(
                onSelected: onAction,
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: HabitAction.edit,
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Tahrirlash'),
                    ),
                  ),
                  PopupMenuItem(
                    value: HabitAction.delete,
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text("O'chirish"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
