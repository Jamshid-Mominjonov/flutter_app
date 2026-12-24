import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../state/vocabulary_controller.dart';

String _percent(double value) => '${(value * 100).round()}%';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<VocabularyController>();
    final stats = controller.stats;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          margin: EdgeInsets.zero,
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: stats.learnedRate,
                        strokeWidth: 10,
                        backgroundColor: theme.colorScheme.surface,
                      ),
                      Center(
                        child: Text(
                          _percent(stats.learnedRate),
                          style: theme.textTheme.titleLarge?.copyWith(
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
                      Text("O'rganilgan so'zlar", style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        '${stats.learned} / ${stats.total}',
                        style: theme.textTheme.headlineSmall,
                      ),
                      Text(
                        "${stats.learning} ta so'z o'rganilmoqda",
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.8,
          children: [
            _StatTile(
              icon: Icons.track_changes,
              label: 'Aniqlik',
              value: _percent(stats.accuracy),
            ),
            _StatTile(
              icon: Icons.today,
              label: 'Bugun takrorlangan',
              value: '${stats.reviewedToday}',
            ),
            _StatTile(
              icon: Icons.check_circle_outline,
              label: "To'g'ri / Xato",
              value: '${stats.correct} / ${stats.wrong}',
            ),
            _StatTile(
              icon: Icons.star,
              label: 'Sevimlilar',
              value: '${stats.favorites}',
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Kategoriyalar', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final category in controller.categories)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(category.name)),
                    Text('${category.learned}/${category.total}'),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: category.rate,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text('Oxirgi mashg\'ulotlar', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (controller.history.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text("Hali mashg'ulot o'tkazilmagan"),
          )
        else
          for (final result in controller.history)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                child: Icon(
                  result.mode == 'Test' ? Icons.quiz : Icons.style,
                  size: 20,
                ),
              ),
              title: Text('${result.mode}: ${result.correct}/${result.total}'),
              subtitle: Text(
                DateFormat('dd.MM.yyyy HH:mm').format(result.takenAt),
              ),
              trailing: Text(
                _percent(result.rate),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: result.rate >= 0.8
                      ? Colors.green
                      : result.rate >= 0.5
                      ? Colors.orange
                      : Colors.red,
                ),
              ),
            ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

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
          ],
        ),
      ),
    );
  }
}
