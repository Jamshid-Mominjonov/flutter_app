import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const ExplicitCustomApp());
}

const Color kBackground = Color(0xFF002630);
const Color kGround = Color(0xFF0B3B47);
const Color kAccent = Color(0xFF7CE35A);
const double kBallSize = 90;

ThemeData explicitCustomTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kAccent,
      brightness: Brightness.dark,
    ),
  );
}

class ExplicitCustomApp extends StatelessWidget {
  const ExplicitCustomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Custom explicit animation',
      debugShowCheckedModeBanner: false,
      theme: explicitCustomTheme(),
      home: const ExplicitCustomScreen(),
    );
  }
}

class BouncePhysics {
  BouncePhysics({this.restitution = 0.6, this.bounces = 6}) {
    var total = 1.0;
    var velocity = 1.0;
    for (var i = 0; i < bounces; i++) {
      velocity *= restitution;
      total += 2 * velocity;
    }
    _total = total + _rest;
  }

  final double restitution;
  final int bounces;
  static const double _rest = 0.6;
  late final double _total;

  ({double height, double impact}) at(double t) {
    var time = t * _total;
    if (time < 1) {
      return (height: 1 - time * time, impact: time > 0.92 ? 1.0 : 0.0);
    }
    time -= 1;
    var velocity = 1.0;
    for (var i = 0; i < bounces; i++) {
      velocity *= restitution;
      final duration = 2 * velocity;
      if (time < duration) {
        final x = time - velocity;
        final height = velocity * velocity - x * x;
        final edge = math.min(time, duration - time);
        final impact = edge < 0.06 ? velocity / restitution : 0.0;
        return (height: height, impact: impact);
      }
      time -= duration;
    }
    return (height: 0.0, impact: 0.0);
  }
}

class BouncingBall extends AnimatedWidget {
  const BouncingBall({
    super.key,
    required Animation<double> animation,
    required this.physics,
    required this.area,
  }) : super(listenable: animation);

  final BouncePhysics physics;
  final Size area;

  Animation<double> get _animation => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    final t = _animation.value;
    final state = physics.at(t);
    final travel = area.height - kBallSize - 12;
    final squash = 0.25 * state.impact.clamp(0.0, 1.0);
    final x = (area.width - kBallSize) * (0.08 + 0.84 * t);
    final y = travel * (1 - state.height);

    return Stack(
      children: [
        Positioned(
          left: x + kBallSize * 0.5 - kBallSize * 0.45 * (1 - state.height * 0.6),
          top: area.height - 14,
          child: Container(
            width: kBallSize * 0.9 * (1 - state.height * 0.6),
            height: 12,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45 * (1 - state.height * 0.7)),
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ),
        Positioned(
          left: x,
          top: y,
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(1 + squash, 1 - squash, 1),
            child: Transform.rotate(
              angle: t * 4 * math.pi,
              child: Image.asset(
                'assets/images/ball.png',
                width: kBallSize,
                height: kBallSize,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ExplicitCustomScreen extends StatefulWidget {
  const ExplicitCustomScreen({super.key});

  @override
  State<ExplicitCustomScreen> createState() => _ExplicitCustomScreenState();
}

class _ExplicitCustomScreenState extends State<ExplicitCustomScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  )..repeat();
  double _restitution = 0.6;
  double _seconds = 3;
  late BouncePhysics _physics = BouncePhysics(restitution: _restitution);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      if (_controller.isAnimating) {
        _controller.stop();
      } else {
        _controller.repeat();
      }
    });
  }

  void _setSpeed(double seconds) {
    setState(() => _seconds = seconds);
    _controller.duration = Duration(milliseconds: (seconds * 1000).round());
    if (_controller.isAnimating) _controller.repeat();
  }

  void _setRestitution(double value) {
    setState(() {
      _restitution = value;
      _physics = BouncePhysics(restitution: value);
    });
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
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 24, 8, 0),
              child: LayoutBuilder(
                builder: (context, constraints) => BouncingBall(
                  animation: _controller,
                  physics: _physics,
                  area: constraints.biggest,
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: kGround,
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _sliderRow(
                  'Sakrash kuchi: ${_restitution.toStringAsFixed(2)}',
                  Slider(
                    value: _restitution,
                    min: 0.3,
                    max: 0.85,
                    activeColor: kAccent,
                    onChanged: _setRestitution,
                  ),
                ),
                _sliderRow(
                  'Davomiylik: ${_seconds.toStringAsFixed(1)} s',
                  Slider(
                    value: _seconds,
                    min: 1,
                    max: 6,
                    activeColor: kAccent,
                    onChanged: _setSpeed,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _togglePlay,
                  style: FilledButton.styleFrom(
                    backgroundColor: kAccent,
                    foregroundColor: kBackground,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: Icon(_controller.isAnimating ? Icons.pause : Icons.play_arrow),
                  label: Text(_controller.isAnimating ? 'Pause' : 'Play'),
                ),
                const SizedBox(height: 10),
                const Text(
                  'BouncingBall extends AnimatedWidget + o\'z fizika hisobi',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderRow(String label, Widget slider) {
    return Row(
      children: [
        SizedBox(
          width: 140,
          child: Text(label, style: const TextStyle(color: Colors.white70)),
        ),
        Expanded(child: slider),
      ],
    );
  }
}
