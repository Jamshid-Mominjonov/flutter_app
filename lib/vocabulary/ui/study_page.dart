import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/vocabulary_controller.dart';
import 'flashcards_page.dart';
import 'quiz_page.dart';

class StudyPage extends StatefulWidget {
  const StudyPage({super.key});

  @override
  State<StudyPage> createState() => _StudyPageState();
}

class _StudyPageState extends State<StudyPage> {
  String? _category;
  int _count = 10;

  Future<void> _start(bool quiz) async {
    final controller = context.read<VocabularyController>();
    final words = await controller.studyWords(
      limit: _count,
      category: _category,
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (words.isEmpty || (quiz && controller.stats.total < 4)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            quiz
                ? "Test uchun lug'atda kamida 4 ta so'z bo'lishi kerak"
                : "Bu kategoriyada so'z yo'q",
          ),
        ),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            quiz ? QuizPage(words: words) : FlashcardsPage(words: words),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<VocabularyController>();
    final names = controller.categoryNames;
    final category = names.contains(_category) ? _category : null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Sozlamalar', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          initialValue: category,
          decoration: const InputDecoration(
            labelText: 'Kategoriya',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('Barcha so\'zlar')),
            for (final name in names)
              DropdownMenuItem(value: name, child: Text(name)),
          ],
          onChanged: (value) => setState(() => _category = value),
        ),
        const SizedBox(height: 16),
        Text("So'zlar soni", style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 5, label: Text('5')),
            ButtonSegment(value: 10, label: Text('10')),
            ButtonSegment(value: 20, label: Text('20')),
          ],
          selected: {_count},
          onSelectionChanged: (value) => setState(() => _count = value.first),
        ),
        const SizedBox(height: 8),
        Text(
          "Avval hali o'rganilmagan so'zlar beriladi. So'z ketma-ket 3 marta "
          "to'g'ri topilsa, \"o'rganilgan\" bo'ladi.",
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        _ModeCard(
          icon: Icons.style,
          color: Colors.indigo,
          title: 'Flashcards',
          subtitle: "Kartani aylantiring va so'zni bilasizmi, belgilang",
          onTap: () => _start(false),
        ),
        const SizedBox(height: 12),
        _ModeCard(
          icon: Icons.quiz,
          color: Colors.deepOrange,
          title: 'Test',
          subtitle: "Inglizcha so'zning to'g'ri tarjimasini 4 ta variantdan toping",
          onTap: () => _start(true),
        ),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: onTap,
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: color.withValues(alpha: 0.15),
          foregroundColor: color,
          child: Icon(icon),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.play_arrow),
      ),
    );
  }
}

class SessionResult extends StatelessWidget {
  const SessionResult({super.key, required this.correct, required this.total});

  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rate = total == 0 ? 0.0 : correct / total;
    final message = rate >= 0.8
        ? "Zo'r natija!"
        : rate >= 0.5
        ? 'Yaxshi, davom eting!'
        : "Ko'proq takrorlash kerak";
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 140,
              height: 140,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(value: rate, strokeWidth: 12),
                  Center(
                    child: Text(
                      '${(rate * 100).round()}%',
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(message, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text("To'g'ri: $correct / $total"),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tugatish'),
            ),
          ],
        ),
      ),
    );
  }
}
