import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/word.dart';
import '../state/vocabulary_controller.dart';
import 'study_page.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key, required this.words});

  final List<Word> words;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _index = 0;
  int _correct = 0;
  List<String> _options = [];
  String? _selected;
  bool _finished = false;

  Word get _word => widget.words[_index];

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final options = await context.read<VocabularyController>().options(_word);
    if (mounted) setState(() => _options = options);
  }

  Future<void> _choose(String option) async {
    if (_selected != null) return;
    final correct = option == _word.uzbek;
    setState(() {
      _selected = option;
      if (correct) _correct++;
    });
    await context.read<VocabularyController>().answer(_word, correct);
  }

  Future<void> _next() async {
    if (_index + 1 >= widget.words.length) {
      await context.read<VocabularyController>().finishSession(
        mode: 'Test',
        total: widget.words.length,
        correct: _correct,
      );
      if (mounted) setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _options = [];
    });
    await _loadOptions();
  }

  Color? _optionColor(String option) {
    if (_selected == null) return null;
    if (option == _word.uzbek) return Colors.green;
    if (option == _selected) return Colors.red;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.words.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(_finished ? 'Natija' : 'Test ${_index + 1}/$total'),
      ),
      body: _finished
          ? SessionResult(correct: _correct, total: total)
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                LinearProgressIndicator(value: _index / total),
                const SizedBox(height: 32),
                Text(
                  _word.english,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_word.transcription.isNotEmpty)
                  Text(
                    _word.transcription,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                const SizedBox(height: 8),
                Text(
                  "To'g'ri tarjimani tanlang",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                if (_options.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else
                  for (final option in _options)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(18),
                          backgroundColor: _optionColor(
                            option,
                          )?.withValues(alpha: 0.15),
                          side: BorderSide(
                            color: _optionColor(option) ?? theme.dividerColor,
                            width: 2,
                          ),
                        ),
                        onPressed: () => _choose(option),
                        child: Text(option, style: theme.textTheme.titleMedium),
                      ),
                    ),
                if (_selected != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _selected == _word.uzbek
                        ? "To'g'ri!"
                        : "Xato. To'g'ri javob: ${_word.uzbek}",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: _selected == _word.uzbek
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _next,
                    child: Text(
                      _index + 1 >= total ? 'Natijani ko\'rish' : 'Keyingi',
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
