import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const ShapesBasicApp());
}

ThemeData shapesBasicTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA259FF)),
  );
}

class ShapesBasicApp extends StatelessWidget {
  const ShapesBasicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basic shapes',
      debugShowCheckedModeBanner: false,
      theme: shapesBasicTheme(),
      home: const ShapesBasicScreen(),
    );
  }
}

class ShapePage {
  const ShapePage(this.name, this.painter, this.size);

  final String name;
  final CustomPainter painter;
  final Size size;
}

class ShapesBasicScreen extends StatefulWidget {
  const ShapesBasicScreen({super.key});

  @override
  State<ShapesBasicScreen> createState() => _ShapesBasicScreenState();
}

class _ShapesBasicScreenState extends State<ShapesBasicScreen> {
  final _controller = PageController();
  int _page = 0;

  static final List<ShapePage> _pages = [
    ShapePage('Circle', CirclePainter(), const Size(92, 92)),
    ShapePage('Square', SquarePainter(), const Size(92, 92)),
    ShapePage('Triangle', TrianglePainter(), const Size(122, 92)),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        centerTitle: true,
        title: Text(_pages[_page].name),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) {
                final page = _pages[index];
                return Center(
                  child: CustomPaint(size: page.size, painter: page.painter),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  GestureDetector(
                    onTap: () => _controller.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _page ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: i == _page
                            ? const Color(0xFFA259FF)
                            : const Color(0xFFD9D9D9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Paint outlinePaint() {
  return Paint()
    ..color = Colors.black
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeJoin = StrokeJoin.miter;
}

class CirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      math.min(size.width, size.height) / 2,
      outlinePaint(),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SquarePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, outlinePaint());
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, outlinePaint());
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
