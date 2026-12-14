import 'package:flutter/material.dart';

void main() {
  runApp(const HeartImplicitCustomApp());
}

const Color kBackground = Color(0xFFFFF1F3);
const Color kRed = Color(0xFFFF2D55);
const Color kText = Color(0xFF2B1B22);

ThemeData heartImplicitCustomTheme() {
  return ThemeData(
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(seedColor: kRed),
  );
}

class HeartImplicitCustomApp extends StatelessWidget {
  const HeartImplicitCustomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heart: custom implicit',
      debugShowCheckedModeBanner: false,
      theme: heartImplicitCustomTheme(),
      home: const HeartImplicitCustomScreen(),
    );
  }
}

class AnimatedHeart extends ImplicitlyAnimatedWidget {
  const AnimatedHeart({
    super.key,
    required this.size,
    required this.color,
    required this.glow,
    super.duration = const Duration(milliseconds: 600),
    super.curve = Curves.elasticOut,
    super.onEnd,
  });

  final double size;
  final Color color;
  final double glow;

  @override
  AnimatedWidgetBaseState<AnimatedHeart> createState() => _AnimatedHeartState();
}

class _AnimatedHeartState extends AnimatedWidgetBaseState<AnimatedHeart> {
  Tween<double>? _size;
  ColorTween? _color;
  Tween<double>? _glow;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _size = visitor(
      _size,
      widget.size,
      (value) => Tween<double>(begin: value as double),
    ) as Tween<double>?;
    _color = visitor(
      _color,
      widget.color,
      (value) => ColorTween(begin: value as Color),
    ) as ColorTween?;
    _glow = visitor(
      _glow,
      widget.glow,
      (value) => Tween<double>(begin: value as double),
    ) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) {
    final size = _size!.evaluate(animation).clamp(10.0, 600.0);
    final color = _color!.evaluate(animation)!;
    final glow = _glow!.evaluate(animation).clamp(0.0, 1.0);
    return SizedBox(
      width: 300,
      height: 300,
      child: Center(
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.45 * glow),
                blurRadius: size * 0.4,
                spreadRadius: size * 0.05,
              ),
            ],
          ),
          child: Icon(Icons.favorite, size: size, color: color),
        ),
      ),
    );
  }
}

class HeartImplicitCustomScreen extends StatefulWidget {
  const HeartImplicitCustomScreen({super.key});

  @override
  State<HeartImplicitCustomScreen> createState() =>
      _HeartImplicitCustomScreenState();
}

class _HeartImplicitCustomScreenState extends State<HeartImplicitCustomScreen> {
  static const List<Color> _colors = [
    kRed,
    Color(0xFFFF8A00),
    Color(0xFFAF52DE),
    Color(0xFF34C759),
    Color(0xFF007AFF),
  ];

  double _size = 140;
  Color _color = kRed;
  bool _pulsing = false;

  void _pulse() => setState(() => _pulsing = true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kBackground,
        title: const Text('Custom implicit'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _pulse,
                child: AnimatedHeart(
                  size: _pulsing ? _size * 1.4 : _size,
                  color: _color,
                  glow: _pulsing ? 1 : 0.3,
                  duration: Duration(milliseconds: _pulsing ? 180 : 700),
                  curve: _pulsing ? Curves.easeOut : Curves.elasticOut,
                  onEnd: () {
                    if (_pulsing) setState(() => _pulsing = false);
                  },
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('Hajm', style: TextStyle(color: kText)),
                    Expanded(
                      child: Slider(
                        value: _size,
                        min: 60,
                        max: 200,
                        activeColor: _color,
                        onChanged: (value) => setState(() => _size = value),
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '${_size.round()}',
                        style: const TextStyle(color: kText),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final color in _colors)
                      GestureDetector(
                        onTap: () => setState(() => _color = color),
                        child: Container(
                          width: 36,
                          height: 36,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: color == _color ? kText : Colors.white,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _pulse,
                  style: FilledButton.styleFrom(
                    backgroundColor: _color,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.favorite),
                  label: const Text('Pulse'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'AnimatedHeart extends ImplicitlyAnimatedWidget '
                  '(size, color, glow)',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black45, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
