import 'package:flutter/material.dart';

void main() {
  runApp(const ImplicitCustomApp());
}

const Color kBackground = Color(0xFF002630);
const Color kGround = Color(0xFF0B3B47);
const Color kAccent = Color(0xFF7CE35A);
const double kBallSize = 110;

ThemeData implicitCustomTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kAccent,
      brightness: Brightness.dark,
    ),
  );
}

class ImplicitCustomApp extends StatelessWidget {
  const ImplicitCustomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Custom implicit animation',
      debugShowCheckedModeBanner: false,
      theme: implicitCustomTheme(),
      home: const ImplicitCustomScreen(),
    );
  }
}

class AnimatedBouncingBall extends ImplicitlyAnimatedWidget {
  const AnimatedBouncingBall({
    super.key,
    required this.drop,
    required this.travel,
    super.duration = const Duration(milliseconds: 1500),
    super.curve = Curves.bounceOut,
  });

  final double drop;
  final double travel;

  @override
  AnimatedWidgetBaseState<AnimatedBouncingBall> createState() =>
      _AnimatedBouncingBallState();
}

class _AnimatedBouncingBallState
    extends AnimatedWidgetBaseState<AnimatedBouncingBall> {
  Tween<double>? _drop;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _drop = visitor(
      _drop,
      widget.drop,
      (value) => Tween<double>(begin: value as double),
    ) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) {
    final drop = _drop?.evaluate(animation) ?? widget.drop;
    final contact = ((drop - 0.94) / 0.06).clamp(0.0, 1.0);
    final squashY = 1 - 0.22 * contact;
    final squashX = 1 + 0.18 * contact;
    final top = drop * widget.travel;

    return SizedBox(
      width: kBallSize * 1.3,
      height: widget.travel + kBallSize + 16,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: kBallSize * (0.3 + 0.6 * drop),
              height: 16,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.1 + 0.35 * drop),
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
          Positioned(
            top: top,
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(squashX, squashY, 1),
              child: Transform.rotate(
                angle: drop * 6.283,
                child: Image.asset(
                  'assets/images/ball.png',
                  width: kBallSize,
                  height: kBallSize,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ImplicitCustomScreen extends StatefulWidget {
  const ImplicitCustomScreen({super.key});

  @override
  State<ImplicitCustomScreen> createState() => _ImplicitCustomScreenState();
}

class _ImplicitCustomScreenState extends State<ImplicitCustomScreen> {
  double _drop = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kBackground,
        title: const Text('Custom implicit'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final travel = constraints.maxHeight - 200 - kBallSize - 16;
          return Column(
            children: [
              SizedBox(
                height: constraints.maxHeight - 200,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedBouncingBall(
                    drop: _drop,
                    travel: travel,
                    curve: _drop > 0.5 ? Curves.bounceOut : Curves.easeOutCubic,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: kGround,
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  child: Column(
                    children: [
                      Text(
                        'Balandlik: ${(100 - _drop * 100).round()}%',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Slider(
                        value: 1 - _drop,
                        activeColor: kAccent,
                        onChanged: (value) => setState(() => _drop = 1 - value),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _drop = 0),
                              child: const Text('Lift'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => setState(() => _drop = 1),
                              style: FilledButton.styleFrom(
                                backgroundColor: kAccent,
                                foregroundColor: kBackground,
                              ),
                              child: const Text('Drop'),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Text(
                        'AnimatedBouncingBall extends ImplicitlyAnimatedWidget',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
