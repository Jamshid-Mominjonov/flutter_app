import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/habit_stats.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_style.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final stats = provider.stats;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            _StatTile(
              icon: Icons.today,
              label: 'Bugun',
              value: percent(stats.today.rate),
              hint: '${stats.today.done} / ${stats.today.total}',
            ),
            _StatTile(
              icon: Icons.date_range,
              label: 'Oxirgi 7 kun',
              value: percent(stats.weekRate),
              hint: "o'rtacha bajarilish",
            ),
            _StatTile(
              icon: Icons.local_fire_department,
              label: 'Eng uzun seriya',
              value: '${stats.bestStreak} kun',
              hint: 'barcha odatlar ichida',
            ),
            _StatTile(
              icon: Icons.check_circle_outline,
              label: 'Jami bajarilgan',
              value: '${stats.totalCompletions}',
              hint: 'marta belgilangan',
            ),
          ],
        ),
        const SizedBox(height: 16),
        _WeekChart(week: stats.week),
        const SizedBox(height: 16),
        Text('Odatlar kesimida', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (stats.summaries.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text("Hali odatlar yo'q")),
          )
        else
          for (final summary in stats.summaries) _HabitStatCard(summary: summary),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.hint,
  });

  final IconData icon;
  final String label;
  final String value;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(hint, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.week});

  final List<DayProgress> week;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Haftalik progress', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in week)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${day.done}/${day.total}',
                            style: theme.textTheme.labelSmall,
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 22,
                            height: 4 + 100 * day.rate,
                            decoration: BoxDecoration(
                              color: day.rate == 1
                                  ? Colors.green
                                  : theme.colorScheme.primary.withValues(
                                      alpha: 0.4 + 0.6 * day.rate,
                                    ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            weekdayName(day.day),
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitStatCard extends StatelessWidget {
  const _HabitStatCard({required this.summary});

  final HabitSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habit = summary.habit;
    final color = habitColor(habit.colorIndex);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          habit.name,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        percent(summary.monthRate),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: summary.monthRate,
                      minHeight: 6,
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.15),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '30 kunlik bajarilish · Joriy seriya: '
                    '${summary.currentStreak} kun · '
                    'Eng uzun: ${summary.bestStreak} kun',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
