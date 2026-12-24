import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/word.dart';
import '../state/vocabulary_controller.dart';
import 'word_form_page.dart';

class WordsPage extends StatefulWidget {
  const WordsPage({super.key});

  @override
  State<WordsPage> createState() => _WordsPageState();
}

class _WordsPageState extends State<WordsPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VocabularyController>();
    if (controller.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SearchBar(
            controller: _search,
            hintText: "Inglizcha yoki o'zbekcha qidirish",
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            onChanged: controller.search,
            trailing: [
              if (controller.query.isNotEmpty)
                IconButton(
                  tooltip: 'Tozalash',
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _search.clear();
                    controller.search('');
                  },
                ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              ChoiceChip(
                label: Text('Hammasi (${controller.stats.total})'),
                selected: controller.category == null,
                onSelected: (_) => controller.selectCategory(null),
              ),
              for (final category in controller.categories) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('${category.name} (${category.total})'),
                  selected: controller.category == category.name,
                  onSelected: (_) => controller.selectCategory(category.name),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<WordFilter>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: WordFilter.all, label: Text('Hammasi')),
                ButtonSegment(
                  value: WordFilter.learning,
                  label: Text("O'rganilmoqda"),
                ),
                ButtonSegment(
                  value: WordFilter.learned,
                  label: Text("O'rganilgan"),
                ),
                ButtonSegment(
                  value: WordFilter.favorite,
                  icon: Icon(Icons.star),
                ),
              ],
              selected: {controller.filter},
              onSelectionChanged: (value) => controller.setFilter(value.first),
            ),
          ),
        ),
        Expanded(
          child: controller.words.isEmpty
              ? const _EmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
                  itemCount: controller.words.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final word = controller.words[index];
                    return WordTile(
                      word: word,
                      onTap: () => showWordDetails(context, word),
                      onFavorite: () => controller.toggleFavorite(word),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class WordTile extends StatelessWidget {
  const WordTile({
    super.key,
    required this.word,
    required this.onTap,
    required this.onFavorite,
  });

  final Word word;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: word.isLearned
            ? Colors.green.withValues(alpha: 0.15)
            : theme.colorScheme.primaryContainer,
        foregroundColor: word.isLearned
            ? Colors.green
            : theme.colorScheme.onPrimaryContainer,
        child: word.isLearned
            ? const Icon(Icons.check)
            : Text(word.english[0].toUpperCase()),
      ),
      title: Text.rich(
        TextSpan(
          text: word.english,
          style: const TextStyle(fontWeight: FontWeight.w600),
          children: [
            if (word.transcription.isNotEmpty)
              TextSpan(
                text: '  ${word.transcription}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
      subtitle: Text('${word.uzbek}  •  ${word.category}'),
      trailing: IconButton(
        tooltip: 'Sevimli',
        onPressed: onFavorite,
        icon: Icon(
          word.isFavorite ? Icons.star : Icons.star_border,
          color: word.isFavorite ? Colors.amber : null,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outline;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 64, color: color),
          const SizedBox(height: 12),
          Text("So'zlar topilmadi", style: TextStyle(color: color)),
        ],
      ),
    );
  }
}

Future<void> showWordDetails(BuildContext context, Word word) {
  final controller = context.read<VocabularyController>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => ChangeNotifierProvider.value(
      value: controller,
      child: WordDetailsSheet(word: word),
    ),
  );
}

class WordDetailsSheet extends StatelessWidget {
  const WordDetailsSheet({super.key, required this.word});

  final Word word;

  Future<void> _delete(BuildContext context) async {
    final controller = context.read<VocabularyController>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    await controller.deleteWord(word);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text("\"${word.english}\" o'chirildi"),
          action: SnackBarAction(
            label: 'Qaytarish',
            onPressed: () => controller.restoreWord(word),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<VocabularyController>();
    final current = controller.words.firstWhere(
      (w) => w.id == word.id,
      orElse: () => word,
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    current.english,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(label: Text(current.category)),
              ],
            ),
            if (current.transcription.isNotEmpty)
              Text(current.transcription, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(current.uzbek, style: theme.textTheme.titleLarge),
            if (current.example.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  current.example,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              "To'g'ri: ${current.correctCount}  •  Xato: ${current.wrongCount}"
              '  •  Seriya: ${current.streak}/3',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => controller.toggleLearned(current),
                  icon: Icon(current.isLearned ? Icons.undo : Icons.check),
                  label: Text(
                    current.isLearned ? "O'rganilmagan qilish" : "O'rganildi",
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    openWordForm(context, current);
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Tahrirlash'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _delete(context),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text("O'chirish"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
