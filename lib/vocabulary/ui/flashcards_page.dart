import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/word.dart';
import '../state/vocabulary_controller.dart';
import 'study_page.dart';

class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({super.key, required this.words});

  final List<Word> words;

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  int _index = 0;
  int _correct = 0;
  bool _flipped = false;
  bool _finished = false;

  Future<void> _answer(bool known) async {
    final controller = context.read<VocabularyController>();
    await controller.answer(widget.words[_index], known);
    if (known) _correct++;
    if (_index + 1 >= widget.words.length) {
      await controller.finishSession(
        mode: 'Flashcards',
        total: widget.words.length,
        correct: _correct,
      );
      if (mounted) setState(() => _finished = true);
      return;
    }
    if (mounted) {
      setState(() {
        _index++;
        _flipped = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.words.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(_finished ? 'Natija' : 'Flashcards ${_index + 1}/$total'),
      ),
      body: _finished
          ? SessionResult(correct: _correct, total: total)
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  LinearProgressIndicator(value: _index / total),
                  const SizedBox(height: 24),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _flipped = !_flipped),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: _flipped ? pi : 0),
                        duration: const Duration(milliseconds: 350),
                        builder: (context, angle, _) {
                          final back = angle > pi / 2;
                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateY(angle),
                            child: back
                                ? Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.rotationY(pi),
                                    child: _CardFace(
                                      word: widget.words[_index],
                                      back: true,
                                    ),
                                  )
                                : _CardFace(
                                    word: widget.words[_index],
                                    back: false,
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _answer(false),
                          icon: const Icon(Icons.close),
                          label: const Text('Bilmayman'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _answer(true),
                          icon: const Icon(Icons.check),
                          label: const Text('Bilaman'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({required this.word, required this.back});

  final Word word;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: back
          ? theme.colorScheme.secondaryContainer
          : theme.colorScheme.primaryContainer,
      child: SizedBox.expand(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                back ? word.uzbek : word.english,
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (!back && word.transcription.isNotEmpty)
                Text(word.transcription, style: theme.textTheme.titleMedium),
              if (back && word.example.isNotEmpty)
                Text(
                  word.example,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              const SizedBox(height: 24),
              Text(
                back ? 'Tarjima' : 'Aylantirish uchun bosing',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
