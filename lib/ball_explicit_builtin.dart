import 'package:flutter/material.dart';

void main() {
  runApp(const ExplicitBuiltInApp());
}

const Color kBackground = Color(0xFF002630);
const Color kGround = Color(0xFF0B3B47);
const Color kAccent = Color(0xFF7CE35A);
const double kBallSize = 110;

ThemeData explicitBuiltInTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kAccent,
      brightness: Brightness.dark,
    ),
  );
}

class ExplicitBuiltInApp extends StatelessWidget {
  const ExplicitBuiltInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Built-in explicit animation',
      debugShowCheckedModeBanner: false,
      theme: explicitBuiltInTheme(),
      home: const ExplicitBuiltInScreen(),
    );
  }
}

class ExplicitBuiltInScreen extends StatefulWidget {
  const ExplicitBuiltInScreen({super.key});

  @override
  State<ExplicitBuiltInScreen> createState() => _ExplicitBuiltInScreenState();
}

class _ExplicitBuiltInScreenState extends State<ExplicitBuiltInScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final Animation<double> _bounce = CurvedAnimation(
    parent: _controller,
    curve: Curves.bounceOut,
  );
  late final Animation<AlignmentGeometry> _alignment = Tween<AlignmentGeometry>(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ).animate(_bounce);
  late final Animation<double> _shadowScale =
      Tween<double>(begin: 0.35, end: 1).animate(_bounce);
  late final Animation<double> _shadowOpacity =
      Tween<double>(begin: 0.3, end: 1).animate(_bounce);

  bool _repeating = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _play() {
    setState(() => _repeating = false);
    _controller.forward(from: 0);
  }

  void _toggleRepeat() {
    setState(() => _repeating = !_repeating);
    if (_repeating) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  void _reset() {
    setState(() => _repeating = false);
    _controller.reset();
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
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: FadeTransition(
                      opacity: _shadowOpacity,
                      child: ScaleTransition(
                        scale: _shadowScale,
                        child: Container(
                          width: kBallSize * 0.9,
                          height: 16,
                          margin: const EdgeInsets.only(bottom: 0),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(50),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AlignTransition(
                      alignment: _alignment,
                      child: RotationTransition(
                        turns: _controller,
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
            ),
          ),
          Container(
            width: double.infinity,
            color: kGround,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => LinearProgressIndicator(
                    value: _controller.value,
                    color: kAccent,
                    backgroundColor: Colors.white12,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _play,
                        style: FilledButton.styleFrom(
                          backgroundColor: kAccent,
                          foregroundColor: kBackground,
                        ),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Play'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _toggleRepeat,
                        icon: Icon(_repeating ? Icons.pause : Icons.repeat),
                        label: Text(_repeating ? 'Stop' : 'Repeat'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      onPressed: _reset,
                      icon: const Icon(Icons.replay),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'AnimationController + AlignTransition, RotationTransition, '
                  'ScaleTransition, FadeTransition',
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
