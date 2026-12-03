import 'package:flutter/material.dart';

void main() {
  runApp(const ChipsApp());
}

ThemeData chipsTheme() {
  return ThemeData(
    scaffoldBackgroundColor: const Color(0xFFFAF8FD),
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F51B5)),
  );
}

class ChipsApp extends StatelessWidget {
  const ChipsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chips',
      debugShowCheckedModeBanner: false,
      theme: chipsTheme(),
      home: const ChipsScreen(),
    );
  }
}

class ChipsScreen extends StatefulWidget {
  const ChipsScreen({super.key});

  @override
  State<ChipsScreen> createState() => _ChipsScreenState();
}

class _ChipsScreenState extends State<ChipsScreen> {
  bool _inputVisible = true;
  bool _choiceSelected = false;
  bool _filterSelected = true;
  bool _outlinedVisible = true;
  final Set<String> _filters = {'Filter 1', 'Filter 3'};
  final List<String> _inputs = ['Filter 1', 'Filter 2', 'Filter 3'];

  void _say(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Chips'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          _centered(
            _inputVisible
                ? InputChip(
                    avatar: const Icon(Icons.accessible),
                    label: const Text('Input'),
                    onPressed: () => _say('Input'),
                    onDeleted: () => setState(() => _inputVisible = false),
                    deleteIcon: const Icon(Icons.cancel, size: 18),
                  )
                : TextButton(
                    onPressed: () => setState(() => _inputVisible = true),
                    child: const Text('Input chipni qaytarish'),
                  ),
          ),
          _centered(
            ChoiceChip(
              label: const Text('Choice'),
              selected: _choiceSelected,
              onSelected: (value) => setState(() => _choiceSelected = value),
            ),
          ),
          _centered(
            FilterChip(
              label: const Text('Filter'),
              selected: _filterSelected,
              onSelected: (value) => setState(() => _filterSelected = value),
            ),
          ),
          _centered(
            ActionChip(
              avatar: const Icon(Icons.palette),
              label: const Text('Chip'),
              onPressed: () => _say('Action chip bosildi'),
            ),
          ),
          _centered(
            _outlinedVisible
                ? Chip(
                    avatar: const Icon(Icons.accessible, size: 18),
                    label: const Text('Chip'),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    side: const BorderSide(color: Colors.black54),
                    onDeleted: () => setState(() => _outlinedVisible = false),
                  )
                : TextButton(
                    onPressed: () => setState(() => _outlinedVisible = true),
                    child: const Text('Chipni qaytarish'),
                  ),
          ),
          _centered(
            InputChip(
              isEnabled: false,
              avatar: const Icon(Icons.accessible),
              label: const Text('Disable'),
              onDeleted: () {},
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(),
          ),
          _title('Filter chip'),
          _wrap([
            for (final name in ['Filter 1', 'Filter 2', 'Filter 3'])
              FilterChip(
                label: Text(name),
                selected: _filters.contains(name),
                onSelected: (value) => setState(() {
                  value ? _filters.add(name) : _filters.remove(name);
                }),
              ),
          ]),
          _title('Input chip'),
          _wrap([
            for (final name in _inputs)
              InputChip(
                label: Text(name),
                onDeleted: () => setState(() => _inputs.remove(name)),
              ),
            if (_inputs.isEmpty)
              ActionChip(
                avatar: const Icon(Icons.refresh),
                label: const Text('Qaytarish'),
                onPressed: () => setState(
                  () => _inputs.addAll(['Filter 1', 'Filter 2', 'Filter 3']),
                ),
              ),
          ]),
          _title('Suggestion chip'),
          _wrap([
            for (final name in ['Suggestion 1', 'Suggestion 2', 'Suggestion 3'])
              ActionChip(
                label: Text(name),
                onPressed: () => _say(name),
              ),
          ]),
        ],
      ),
    );
  }

  Widget _centered(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(child: child),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(fontSize: 15, letterSpacing: 0.5),
        ),
      ),
    );
  }

  Widget _wrap(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Wrap(spacing: 8, runSpacing: 8, children: children),
    );
  }
}
