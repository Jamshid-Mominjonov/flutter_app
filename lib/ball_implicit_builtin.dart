import 'package:flutter/material.dart';

void main() {
  runApp(const ImplicitBuiltInApp());
}

const Color kBackground = Color(0xFF002630);
const Color kGround = Color(0xFF0B3B47);
const Color kAccent = Color(0xFF7CE35A);
const double kBallSize = 110;

ThemeData implicitBuiltInTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kAccent,
      brightness: Brightness.dark,
    ),
  );
}

class ImplicitBuiltInApp extends StatelessWidget {
  const ImplicitBuiltInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Built-in implicit animation',
      debugShowCheckedModeBanner: false,
      theme: implicitBuiltInTheme(),
      home: const ImplicitBuiltInScreen(),
    );
  }
}

class ImplicitBuiltInScreen extends StatefulWidget {
  const ImplicitBuiltInScreen({super.key});

  @override
  State<ImplicitBuiltInScreen> createState() => _ImplicitBuiltInScreenState();
}

class _ImplicitBuiltInScreenState extends State<ImplicitBuiltInScreen> {
  static const _duration = Duration(milliseconds: 1400);
  bool _down = false;

  void _toggle() => setState(() => _down = !_down);

  @override
  Widget build(BuildContext context) {
    final curve = _down ? Curves.bounceOut : Curves.easeOutCubic;
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kBackground,
        title: const Text('Built-in implicit'),
      ),
      body: GestureDetector(
        onTap: _toggle,
        behavior: HitTestBehavior.opaque,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final groundTop = constraints.maxHeight - 140;
            final floor = groundTop - kBallSize;
            const top = 30.0;
            final left = (constraints.maxWidth - kBallSize) / 2;
            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: groundTop,
                  bottom: 0,
                  child: Container(color: kGround),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: groundTop - 8,
                  child: Center(
                    child: AnimatedContainer(
                      duration: _duration,
                      curve: curve,
                      width: _down ? kBallSize * 0.9 : kBallSize * 0.35,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: _down ? 0.45 : 0.15),
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: _duration,
                  curve: curve,
                  left: left,
                  top: _down ? floor : top,
                  child: AnimatedRotation(
                    duration: _duration,
                    curve: curve,
                    turns: _down ? 1 : 0,
                    child: Image.asset(
                      'assets/images/ball.png',
                      width: kBallSize,
                      height: kBallSize,
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 24,
                  child: Column(
                    children: [
                      const Text(
                        'AnimatedPositioned + AnimatedRotation + AnimatedContainer, '
                        'curve: Curves.bounceOut',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _toggle,
                        style: FilledButton.styleFrom(
                          backgroundColor: kAccent,
                          foregroundColor: kBackground,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: Icon(_down ? Icons.arrow_upward : Icons.arrow_downward),
                        label: Text(_down ? 'Lift' : 'Drop'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
