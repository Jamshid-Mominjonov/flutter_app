import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/word.dart';
import '../state/vocabulary_controller.dart';

Future<void> openWordForm(BuildContext context, [Word? word]) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => WordFormPage(word: word)),
  );
}

class WordFormPage extends StatefulWidget {
  const WordFormPage({super.key, this.word});

  final Word? word;

  @override
  State<WordFormPage> createState() => _WordFormPageState();
}

class _WordFormPageState extends State<WordFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _english = TextEditingController(text: widget.word?.english);
  late final _uzbek = TextEditingController(text: widget.word?.uzbek);
  late final _transcription = TextEditingController(
    text: widget.word?.transcription,
  );
  late final _example = TextEditingController(text: widget.word?.example);
  late final _category = TextEditingController(
    text: widget.word?.category ?? 'Umumiy',
  );
  bool _saving = false;
  String? _error;

  bool get _isNew => widget.word == null;

  @override
  void dispose() {
    _english.dispose();
    _uzbek.dispose();
    _transcription.dispose();
    _example.dispose();
    _category.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? "To'ldirish shart" : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final base =
        widget.word ?? Word(english: '', uzbek: '', createdAt: DateTime.now());
    final category = _category.text.trim();
    final word = base.copyWith(
      english: _english.text.trim(),
      uzbek: _uzbek.text.trim(),
      transcription: _transcription.text.trim(),
      example: _example.text.trim(),
      category: category.isEmpty ? 'Umumiy' : category,
    );
    final error = await context.read<VocabularyController>().saveWord(word);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<VocabularyController>().categoryNames;
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? "Yangi so'z" : "So'zni tahrirlash")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            TextFormField(
              controller: _english,
              autofocus: _isNew,
              decoration: const InputDecoration(
                labelText: "Inglizcha so'z",
                prefixIcon: Icon(Icons.translate),
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _transcription,
              decoration: const InputDecoration(
                labelText: 'Transkripsiya (ixtiyoriy)',
                hintText: '/ˈæp.əl/',
                prefixIcon: Icon(Icons.record_voice_over_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _uzbek,
              decoration: const InputDecoration(
                labelText: "O'zbekcha tarjimasi",
                prefixIcon: Icon(Icons.language),
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _example,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Misol gap (ixtiyoriy)',
                prefixIcon: Icon(Icons.format_quote),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _category,
              decoration: const InputDecoration(
                labelText: 'Kategoriya',
                prefixIcon: Icon(Icons.folder_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final name in categories)
                  ActionChip(
                    label: Text(name),
                    onPressed: () => setState(() => _category.text = name),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save),
              label: const Text('Saqlash'),
            ),
          ],
        ),
      ),
    );
  }
}
