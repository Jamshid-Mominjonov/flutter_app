import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const HeartExplicitCustomApp());
}

const Color kBackground = Color(0xFF1A0B12);
const Color kRed = Color(0xFFFF2D55);
const Color kText = Color(0xFFFFE4EA);

ThemeData heartExplicitCustomTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kRed,
      brightness: Brightness.dark,
    ),
  );
}

class HeartExplicitCustomApp extends StatelessWidget {
  const HeartExplicitCustomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heart: custom explicit',
      debugShowCheckedModeBanner: false,
      theme: heartExplicitCustomTheme(),
      home: const HeartExplicitCustomScreen(),
    );
  }
}

double beatAt(double t) {
  double bump(double center, double width) {
    final x = (t - center) / width;
    return math.exp(-x * x);
  }

  return bump(0.08, 0.05) + 0.6 * bump(0.26, 0.05);
}

class HeartBeat extends AnimatedWidget {
  const HeartBeat({super.key, required Animation<double> animation})
      : super(listenable: animation);

  Animation<double> get _animation => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    final t = _animation.value;
    final beat = beatAt(t);
    return SizedBox(
      width: 320,
      height: 320,
      child: CustomPaint(
        painter: RipplePainter(t),
        child: Center(
          child: Transform.scale(
            scale: 1 + 0.22 * beat,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kRed.withValues(alpha: 0.25 + 0.4 * beat),
                    blurRadius: 50 + 30 * beat,
                  ),
                ],
              ),
              child: const Icon(Icons.favorite, size: 140, color: kRed),
            ),
          ),
        ),
      ),
    );
  }
}

class RipplePainter extends CustomPainter {
  RipplePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (final start in [0.08, 0.26]) {
      var progress = t - start;
      if (progress < 0) progress += 1;
      if (progress > 0.7) continue;
      final p = progress / 0.7;
      final paint = Paint()
        ..color = kRed.withValues(alpha: (1 - p) * 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - p) + 1;
      canvas.drawCircle(center, 70 + 90 * p, paint);
    }
  }

  @override
  bool shouldRepaint(RipplePainter oldDelegate) => oldDelegate.t != t;
}

class EcgLine extends AnimatedWidget {
  const EcgLine({super.key, required Animation<double> animation})
      : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    return CustomPaint(
      size: const Size(double.infinity, 70),
      painter: EcgPainter(t),
    );
  }
}

class EcgPainter extends CustomPainter {
  EcgPainter(this.t);

  final double t;

  double _signal(double phase) {
    phase = phase - phase.floorToDouble();
    double bump(double center, double width, double height) {
      final x = (phase - center) / width;
      return height * math.exp(-x * x);
    }

    return bump(0.06, 0.012, -0.25) +
        bump(0.08, 0.012, 1.0) +
        bump(0.10, 0.012, -0.35) +
        bump(0.26, 0.03, 0.3);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    const cycles = 2.0;
    for (var x = 0.0; x <= size.width; x += 2) {
      final phase = t + (x / size.width - 1) * cycles;
      final y = size.height * 0.6 - _signal(phase) * size.height * 0.5;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = kRed
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(EcgPainter oldDelegate) => oldDelegate.t != t;
}

class HeartExplicitCustomScreen extends StatefulWidget {
  const HeartExplicitCustomScreen({super.key});

  @override
  State<HeartExplicitCustomScreen> createState() =>
      _HeartExplicitCustomScreenState();
}

class _HeartExplicitCustomScreenState extends State<HeartExplicitCustomScreen>
    with SingleTickerProviderStateMixin {
  double _bpm = 72;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _beat,
  )..repeat();

  Duration get _beat => Duration(milliseconds: (60000 / _bpm).round());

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
        _controller.repeat();
      }
    });
  }

  void _setBpm(double bpm) {
    setState(() => _bpm = bpm);
    _controller.duration = _beat;
    if (_controller.isAnimating) _controller.repeat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kBackground,
        title: const Text('Custom explicit'),
      ),
      body: Column(
        children: [
          Expanded(child: Center(child: HeartBeat(animation: _controller))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: EcgLine(animation: _controller),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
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
                FilledButton.icon(
                  onPressed: _toggle,
                  style: FilledButton.styleFrom(
                    backgroundColor: kRed,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: Icon(
                    _controller.isAnimating ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(_controller.isAnimating ? 'Stop' : 'Start'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'HeartBeat extends AnimatedWidget: "lub-dub" urish, '
                  'to\'lqinlar va EKG chizig\'i',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
