import 'package:flutter/material.dart';

void main() {
  runApp(const ShapesAdvancedApp());
}

ThemeData shapesAdvancedTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA259FF)),
  );
}

class ShapesAdvancedApp extends StatelessWidget {
  const ShapesAdvancedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Advanced shapes',
      debugShowCheckedModeBanner: false,
      theme: shapesAdvancedTheme(),
      home: const ShapesAdvancedScreen(),
    );
  }
}

class ShapePage {
  const ShapePage(this.name, this.painter, this.size);

  final String name;
  final CustomPainter painter;
  final Size size;
}

class ShapesAdvancedScreen extends StatefulWidget {
  const ShapesAdvancedScreen({super.key});

  @override
  State<ShapesAdvancedScreen> createState() => _ShapesAdvancedScreenState();
}

class _ShapesAdvancedScreenState extends State<ShapesAdvancedScreen> {
  final _controller = PageController();
  int _page = 0;

  static final List<ShapePage> _pages = [
    ShapePage('Diamond', DiamondPainter(), const Size(122, 122)),
    ShapePage('Hexagon', HexagonPainter(), const Size(152, 122)),
    ShapePage('3D Box', BoxPainter(), const Size(146, 96)),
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

class DiamondPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(0, size.height / 2)
      ..close();
    canvas.drawPath(path, outlinePaint());
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HexagonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final quarter = size.width / 4;
    final path = Path()
      ..moveTo(quarter, 0)
      ..lineTo(size.width - quarter, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(size.width - quarter, size.height)
      ..lineTo(quarter, size.height)
      ..lineTo(0, size.height / 2)
      ..close();
    canvas.drawPath(path, outlinePaint());
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const depthX = 19.0;
    const depthY = 17.0;
    final fill = Paint()..color = const Color(0xFF008B87);
    final edge = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final top = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - depthX, 0)
      ..lineTo(size.width, depthY)
      ..lineTo(depthX, depthY)
      ..close();
    final left = Path()
      ..moveTo(0, 0)
      ..lineTo(depthX, depthY)
      ..lineTo(depthX, size.height)
      ..lineTo(0, size.height - depthY)
      ..close();
    final front = Rect.fromLTRB(depthX, depthY, size.width, size.height);

    canvas.drawPath(left, fill);
    canvas.drawPath(top, fill);
    canvas.drawRect(front, fill);
    canvas.drawPath(top, edge);
    canvas.drawPath(left, edge);
    canvas.drawRect(front, edge);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
