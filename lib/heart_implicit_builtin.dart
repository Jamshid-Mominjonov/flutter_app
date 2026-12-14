import 'package:flutter/material.dart';

void main() {
  runApp(const HeartImplicitBuiltInApp());
}

const Color kBackground = Color(0xFFFFF1F3);
const Color kRed = Color(0xFFFF2D55);
const Color kGrey = Color(0xFFB8B8C0);
const Color kText = Color(0xFF2B1B22);

ThemeData heartImplicitBuiltInTheme() {
  return ThemeData(
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(seedColor: kRed),
  );
}

class HeartImplicitBuiltInApp extends StatelessWidget {
  const HeartImplicitBuiltInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heart: built-in implicit',
      debugShowCheckedModeBanner: false,
      theme: heartImplicitBuiltInTheme(),
      home: const HeartImplicitBuiltInScreen(),
    );
  }
}

class HeartImplicitBuiltInScreen extends StatefulWidget {
  const HeartImplicitBuiltInScreen({super.key});

  @override
  State<HeartImplicitBuiltInScreen> createState() =>
      _HeartImplicitBuiltInScreenState();
}

class _HeartImplicitBuiltInScreenState
    extends State<HeartImplicitBuiltInScreen> {
  bool _liked = false;
  bool _pulse = false;
  bool _big = false;
  int _likes = 128;

  void _toggleLike() {
    setState(() {
      _liked = !_liked;
      _likes += _liked ? 1 : -1;
      _pulse = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kBackground,
        title: const Text('Built-in implicit'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _toggleLike,
                child: AnimatedScale(
                  scale: _pulse ? 1.35 : 1,
                  duration: Duration(milliseconds: _pulse ? 160 : 420),
                  curve: _pulse ? Curves.easeOut : Curves.elasticOut,
                  onEnd: () {
                    if (_pulse) setState(() => _pulse = false);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOutBack,
                    width: _big ? 240 : 150,
                    height: _big ? 240 : 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: kRed.withValues(alpha: _liked ? 0.35 : 0),
                          blurRadius: 60,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: FittedBox(
                      child: TweenAnimationBuilder<Color?>(
                        tween: ColorTween(end: _liked ? kRed : kGrey),
                        duration: const Duration(milliseconds: 300),
                        builder: (context, color, _) =>
                            Icon(Icons.favorite, color: color),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: child,
            ),
            child: Text(
              '$_likes likes',
              key: ValueKey(_likes),
              style: const TextStyle(
                color: kText,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                SwitchListTile(
                  value: _big,
                  activeThumbColor: kRed,
                  title: const Text('Katta yurak (resize)'),
                  onChanged: (value) => setState(() => _big = value),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _toggleLike,
                  style: FilledButton.styleFrom(
                    backgroundColor: kRed,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: Icon(_liked ? Icons.favorite : Icons.favorite_border),
                  label: Text(_liked ? 'Unlike' : 'Like'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'AnimatedScale (pulse) + AnimatedContainer (resize) + '
                  'AnimatedSwitcher',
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
