import 'package:flutter/material.dart';

void main() {
  runApp(const MergeWordsApp());
}

const Color kNavy = Color(0xFF0B3D5C);
const Color kNavyDark = Color(0xFF072A40);
const Color kTile = Color(0xFF0E4A6B);
const Color kGreyText = Color(0xFF4A5560);
const Color kPillGrey = Color(0xFFEEF0F2);

const Color kRed = Color(0xFFE86A6A);
const Color kBlue = Color(0xFF64B5F6);
const Color kYellow = Color(0xFFFFD166);
const Color kPurple = Color(0xFF7E57C2);
const Color kTeal = Color(0xFF1DD3A7);
const Color kGreen = Color(0xFF8BD94A);
const Color kOrange = Color(0xFFFF8A5C);

ThemeData mergeWordsTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kNavy),
  );
}

class MergeWordsApp extends StatelessWidget {
  const MergeWordsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Merge Words',
      debugShowCheckedModeBanner: false,
      theme: mergeWordsTheme(),
      home: const MergeWordsScreen(),
    );
  }
}

class WordPart {
  const WordPart({
    required this.word,
    required this.emoji,
    required this.color,
    this.start = 0,
    int? end,
  }) : _end = end;

  final String word;
  final String emoji;
  final Color color;
  final int start;
  final int? _end;

  int get end => _end ?? word.length;
  int get usedLength => end - start;
}

class Level {
  const Level({
    required this.first,
    required this.second,
    required this.answer,
    required this.hint,
    required this.letters,
  });

  final WordPart first;
  final WordPart second;
  final String answer;
  final String hint;
  final String letters;

  bool fromFirst(int index) => index < first.usedLength;

  bool fromSecond(int index) =>
      index >= answer.length - second.usedLength;
}

const List<Level> kLevels = [
  Level(
    first: WordPart(word: 'BOW', emoji: '🏹', color: kRed),
    second: WordPart(word: 'OWL', emoji: '🦉', color: kBlue),
    answer: 'BOWL',
    hint: 'a vessel or a container',
    letters: 'OLWB',
  ),
  Level(
    first: WordPart(word: 'BEE', emoji: '🐝', color: kYellow, end: 2),
    second: WordPart(word: 'EAR', emoji: '👂', color: kPurple),
    answer: 'BEAR',
    hint: 'a large & heavy animal',
    letters: 'RABE',
  ),
  Level(
    first: WordPart(word: 'PAN', emoji: '🍳', color: kTeal),
    second: WordPart(word: 'ANT', emoji: '🐜', color: kRed),
    answer: 'PANT',
    hint: 'short & quick breaths',
    letters: 'NPAT',
  ),
  Level(
    first: WordPart(word: 'TEA', emoji: '🍵', color: kRed),
    second: WordPart(word: 'EAR', emoji: '👂', color: kYellow),
    answer: 'TEAR',
    hint: 'a drop from a person\'s eye',
    letters: 'TRAE',
  ),
  Level(
    first: WordPart(word: 'BEE', emoji: '🐝', color: kGreen, end: 2),
    second: WordPart(word: 'GUN', emoji: '🔫', color: kOrange),
    answer: 'BEGUN',
    hint: 'start',
    letters: 'EOUNBG',
  ),
  Level(
    first: WordPart(word: 'BRAIN', emoji: '🧠', color: kYellow, start: 1),
    second: WordPart(word: 'BOW', emoji: '🎀', color: kRed),
    answer: 'RAINBOW',
    hint: 'a seven color arch',
    letters: 'OEBRAWINP',
  ),
  Level(
    first: WordPart(word: 'LEMON', emoji: '🍋', color: kBlue, start: 2),
    second: WordPart(word: 'KEY', emoji: '🔑', color: kGreen),
    answer: 'MONKEY',
    hint: 'animal that lives on trees',
    letters: 'MOLEKSNY',
  ),
  Level(
    first: WordPart(word: 'BOOK', emoji: '📕', color: kGreen),
    second: WordPart(word: 'KING', emoji: '🤴', color: kOrange),
    answer: 'BOOKING',
    hint: 'reserving ticket',
    letters: 'KNVGYHBISOZMU',
  ),
];

class DragItem {
  const DragItem(this.tile, {this.fromSlot});

  final int tile;
  final int? fromSlot;
}

class MergeWordsScreen extends StatefulWidget {
  const MergeWordsScreen({super.key});

  @override
  State<MergeWordsScreen> createState() => _MergeWordsScreenState();
}

class _MergeWordsScreenState extends State<MergeWordsScreen> {
  int _levelIndex = 0;
  int _coins = 1000;
  late List<int?> _slots;
  bool _wrong = false;
  final Set<int> _solved = {};

  Level get _level => kLevels[_levelIndex];

  @override
  void initState() {
    super.initState();
    _resetSlots();
  }

  void _resetSlots() {
    _slots = List<int?>.filled(_level.answer.length, null);
    _wrong = false;
  }

  void _goToLevel(int index) {
    setState(() {
      _levelIndex = index;
      _resetSlots();
    });
  }

  bool _tileUsed(int tile) => _slots.contains(tile);

  int? get _activeSlot {
    final index = _slots.indexOf(null);
    return index == -1 ? null : index;
  }

  void _placeInSlot(DragItem item, int slot) {
    setState(() {
      final existing = _slots[slot];
      if (item.fromSlot != null) {
        _slots[item.fromSlot!] = existing;
      }
      _slots[slot] = item.tile;
      _wrong = false;
    });
    _checkAnswer();
  }

  void _tapTile(int tile) {
    final slot = _activeSlot;
    if (slot == null || _tileUsed(tile)) return;
    _placeInSlot(DragItem(tile), slot);
  }

  void _returnFromSlot(int slot) {
    setState(() {
      _slots[slot] = null;
      _wrong = false;
    });
  }

  bool _correctlyPlaced(int tile) {
    final slot = _slots.indexOf(tile);
    return slot != -1 && _level.answer[slot] == _level.letters[tile];
  }

  void _useHint() {
    const cost = 50;
    if (_coins < cost) {
      _say('Tanga yetarli emas');
      return;
    }
    for (var i = 0; i < _slots.length; i++) {
      final current = _slots[i];
      final expected = _level.answer[i];
      if (current != null && _level.letters[current] == expected) continue;
      int? tile;
      for (var t = 0; t < _level.letters.length; t++) {
        if (_level.letters[t] == expected && !_correctlyPlaced(t)) {
          tile = t;
          break;
        }
      }
      if (tile == null) return;
      final chosen = tile;
      setState(() {
        _coins -= cost;
        final oldSlot = _slots.indexOf(chosen);
        if (oldSlot != -1) _slots[oldSlot] = null;
        _slots[i] = chosen;
        _wrong = false;
      });
      _say('Yordam: -$cost tanga');
      _checkAnswer();
      return;
    }
  }

  void _checkAnswer() {
    if (_slots.contains(null)) return;
    final word = _slots.map((t) => _level.letters[t!]).join();
    if (word != _level.answer) {
      setState(() => _wrong = true);
      return;
    }
    final firstTime = _solved.add(_levelIndex);
    if (firstTime) setState(() => _coins += 20);
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _showWinDialog(firstTime);
    });
  }

  void _showWinDialog(bool rewarded) {
    final isLast = _levelIndex == kLevels.length - 1;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Barakalla! 🎉', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_level.first.emoji} + ${_level.second.emoji}',
              style: const TextStyle(fontSize: 40),
            ),
            const SizedBox(height: 12),
            Text(
              _level.answer,
              style: const TextStyle(
                color: kNavy,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
            if (rewarded) ...[
              const SizedBox(height: 8),
              const Text('+20 tanga', style: TextStyle(color: kGreyText)),
            ],
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kNavy),
            onPressed: () {
              Navigator.pop(context);
              _goToLevel(isLast ? 0 : _levelIndex + 1);
            },
            child: Text(isLast ? 'Boshidan boshlash' : 'Keyingi daraja'),
          ),
        ],
      ),
    );
  }

  void _showLevels() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Darajalar',
                style: TextStyle(
                  color: kNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < kLevels.length; i++)
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _goToLevel(i);
                      },
                      child: Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _solved.contains(i) ? kGreen : kTile,
                          borderRadius: BorderRadius.circular(10),
                          border: i == _levelIndex
                              ? Border.all(color: kYellow, width: 3)
                              : null,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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

  void _say(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _zoom(WordPart part) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(part.emoji, style: const TextStyle(fontSize: 140)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _topBar(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final imageHeight =
                      (constraints.maxHeight - 80).clamp(80.0, 190.0);
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: _imageCard(_level.first, imageHeight),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _imageCard(_level.second, imageHeight),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            _hintBar(),
            const SizedBox(height: 4),
            _answerBar(),
            const SizedBox(height: 24),
            _tray(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Column(
              children: [
                const Text(
                  'LEVEL',
                  style: TextStyle(
                    color: kGreyText,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  '${_levelIndex + 1}',
                  style: const TextStyle(
                    color: kGreyText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _useHint,
            child: Container(
              padding: const EdgeInsets.fromLTRB(6, 6, 24, 6),
              decoration: BoxDecoration(
                color: kPillGrey,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.monetization_on,
                    color: Color(0xFFF5A623),
                    size: 32,
                  ),
                  const SizedBox(width: 20),
                  Text(
                    '$_coins',
                    style: const TextStyle(
                      color: kGreyText,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _showLevels,
            icon: const Icon(
              Icons.format_list_bulleted,
              color: kGreyText,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageCard(WordPart part, double imageHeight) {
    const darken = Color(0x33000000);
    return Container(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(color: Color(0xFFBDBDBD), offset: Offset(10, 10)),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: imageHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFD5D5D5)),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            ),
            child: Stack(
              children: [
                Center(
                  child: FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        part.emoji,
                        style: const TextStyle(fontSize: 96),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => _zoom(part),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E0E0),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.zoom_in,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 38,
            width: double.infinity,
            color: part.color,
            alignment: Alignment.center,
            child: _dots(part),
          ),
          Container(
            height: 12,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Color.alphaBlend(darken, part.color),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(6)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dots(WordPart part) {
    Widget dot(Color color) => Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < part.start; i++) dot(Colors.white),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < part.usedLength; i++) dot(part.color),
            ],
          ),
        ),
        for (var i = part.end; i < part.word.length; i++) dot(Colors.white),
      ],
    );
  }

  Widget _hintBar() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        color: kNavy,
        borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
        boxShadow: [BoxShadow(color: kNavyDark, offset: Offset(0, 3))],
      ),
      child: Text(
        _level.hint,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _answerBar() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: const BoxDecoration(
        color: kNavy,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(6)),
        boxShadow: [BoxShadow(color: kNavyDark, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          FittedBox(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _slots.length; i++) _slot(i),
              ],
            ),
          ),
          if (_wrong)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Noto\'g\'ri, harflarni almashtirib ko\'ring',
                style: TextStyle(color: Color(0xFFFF9A9A), fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _slot(int index) {
    const size = 36.0;
    final tile = _slots[index];
    final inFirst = _level.fromFirst(index);
    final inSecond = _level.fromSecond(index);
    final top = inFirst ? _level.first.color : _level.second.color;
    final bottom = inSecond ? _level.second.color : _level.first.color;
    final active = index == _activeSlot;

    final box = Container(
      width: size,
      height: size,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: _wrong
              ? const Color(0xFFFF6B6B)
              : active
                  ? const Color(0xFFB0B8C0)
                  : Colors.transparent,
          width: 3,
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, top, bottom, bottom],
          stops: const [0, 0.5, 0.5, 1],
        ),
      ),
      alignment: Alignment.center,
      child: tile == null
          ? null
          : Text(
              _level.letters[tile],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
    );

    return DragTarget<DragItem>(
      onWillAcceptWithDetails: (details) => details.data.fromSlot != index,
      onAcceptWithDetails: (details) => _placeInSlot(details.data, index),
      builder: (context, candidates, rejected) {
        final highlighted = candidates.isNotEmpty;
        final content = AnimatedScale(
          scale: highlighted ? 1.15 : 1,
          duration: const Duration(milliseconds: 120),
          child: box,
        );
        if (tile == null) return content;
        return Draggable<DragItem>(
          data: DragItem(tile, fromSlot: index),
          feedback: _LetterTile(letter: _level.letters[tile], lifted: true),
          childWhenDragging: Opacity(opacity: 0.4, child: content),
          child: GestureDetector(
            onTap: () => _returnFromSlot(index),
            child: content,
          ),
        );
      },
    );
  }

  Widget _tray() {
    return DragTarget<DragItem>(
      onWillAcceptWithDetails: (details) => details.data.fromSlot != null,
      onAcceptWithDetails: (details) => _returnFromSlot(details.data.fromSlot!),
      builder: (context, candidates, rejected) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 10,
            children: [
              for (var i = 0; i < _level.letters.length; i++) _trayTile(i),
            ],
          ),
        );
      },
    );
  }

  Widget _trayTile(int index) {
    final letter = _level.letters[index];
    if (_tileUsed(index)) {
      return const _EmptyTile();
    }
    return Draggable<DragItem>(
      data: DragItem(index),
      feedback: _LetterTile(letter: letter, lifted: true),
      childWhenDragging: const _EmptyTile(),
      child: GestureDetector(
        onTap: () => _tapTile(index),
        child: _LetterTile(letter: letter),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.letter, this.lifted = false});

  final String letter;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: kTile,
          borderRadius: BorderRadius.circular(7),
          boxShadow: [
            const BoxShadow(color: kNavyDark, offset: Offset(0, 4)),
            BoxShadow(
              color: lifted ? Colors.black38 : const Color(0xFFBDBDBD),
              offset: lifted ? const Offset(0, 10) : const Offset(5, 7),
              blurRadius: lifted ? 12 : 0,
            ),
          ],
        ),
        child: Text(
          letter,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _EmptyTile extends StatelessWidget {
  const _EmptyTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFEDEFF1),
        borderRadius: BorderRadius.circular(7),
      ),
    );
  }
}
