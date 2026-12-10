import 'package:flutter/material.dart';

void main() {
  runApp(const ShapesLinesApp());
}

ThemeData shapesLinesTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA259FF)),
  );
}

class ShapesLinesApp extends StatelessWidget {
  const ShapesLinesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lines',
      debugShowCheckedModeBanner: false,
      theme: shapesLinesTheme(),
      home: const ShapesLinesScreen(),
    );
  }
}

class ShapePage {
  const ShapePage(this.name, this.painter, this.size);

  final String name;
  final CustomPainter painter;
  final Size size;
}

class ShapesLinesScreen extends StatefulWidget {
  const ShapesLinesScreen({super.key});

  @override
  State<ShapesLinesScreen> createState() => _ShapesLinesScreenState();
}

class _ShapesLinesScreenState extends State<ShapesLinesScreen> {
  final _controller = PageController();
  int _page = 0;

  static final List<ShapePage> _pages = [
    ShapePage('Line', LinePainter(), const Size(108, 4)),
    ShapePage('Plus', PlusPainter(), const Size(108, 102)),
    ShapePage('Cross', CrossPainter(), const Size(78, 78)),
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

class LinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), outlinePaint());
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PlusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = outlinePaint();
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = outlinePaint();
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
