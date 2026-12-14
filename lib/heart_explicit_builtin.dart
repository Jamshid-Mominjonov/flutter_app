import 'package:flutter/material.dart';

void main() {
  runApp(const HeartExplicitBuiltInApp());
}

const Color kBackground = Color(0xFFFFF1F3);
const Color kRed = Color(0xFFFF2D55);
const Color kText = Color(0xFF2B1B22);

ThemeData heartExplicitBuiltInTheme() {
  return ThemeData(
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(seedColor: kRed),
  );
}

class HeartExplicitBuiltInApp extends StatelessWidget {
  const HeartExplicitBuiltInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heart: built-in explicit',
      debugShowCheckedModeBanner: false,
      theme: heartExplicitBuiltInTheme(),
      home: const HeartExplicitBuiltInScreen(),
    );
  }
}

class HeartExplicitBuiltInScreen extends StatefulWidget {
  const HeartExplicitBuiltInScreen({super.key});

  @override
  State<HeartExplicitBuiltInScreen> createState() =>
      _HeartExplicitBuiltInScreenState();
}

class _HeartExplicitBuiltInScreenState extends State<HeartExplicitBuiltInScreen>
    with SingleTickerProviderStateMixin {
  double _bpm = 72;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _halfBeat,
  )..repeat(reverse: true);

  late final Animation<double> _scale = Tween<double>(begin: 0.85, end: 1.15)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  late final Animation<double> _glow = Tween<double>(begin: 0.4, end: 1)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

  Duration get _halfBeat => Duration(milliseconds: (30000 / _bpm).round());

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_controller.isAnimating) {
        _controller.stop();
      } else {
        _controller.repeat(reverse: true);
      }
    });
  }

  void _setBpm(double bpm) {
    setState(() => _bpm = bpm);
    _controller.duration = _halfBeat;
    if (_controller.isAnimating) _controller.repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kBackground,
        title: const Text('Built-in explicit'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ScaleTransition(
                scale: _scale,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    FadeTransition(
                      opacity: _glow,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: kRed.withValues(alpha: 0.5),
                              blurRadius: 70,
                              spreadRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Icon(Icons.favorite, size: 180, color: kRed),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              children: [
                Text(
                  '${_bpm.round()} BPM',
                  style: const TextStyle(
                    color: kText,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Slider(
                  value: _bpm,
                  min: 40,
                  max: 180,
                  activeColor: kRed,
                  onChanged: _setBpm,
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _toggle,
                  style: FilledButton.styleFrom(
                    backgroundColor: kRed,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: Icon(
                    _controller.isAnimating ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(_controller.isAnimating ? 'Stop' : 'Start'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'AnimationController.repeat(reverse: true) + '
                  'ScaleTransition + FadeTransition',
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
