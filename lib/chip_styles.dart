import 'dart:ui';

import 'package:flutter/material.dart';

void main() {
  runApp(const ChipStylesApp());
}

const Color kGreyBorder = Color(0xFFD0D5DD);
const Color kTextDark = Color(0xFF344054);
const Color kTeal = Color(0xFF0E9384);
const Color kBlue = Color(0xFF2F6FED);
const Color kBlueLight = Color(0xFFE8F0FE);
const Color kPink = Color(0xFFE85CF0);
const Color kRed = Color(0xFFF0446B);

ThemeData chipStylesTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kBlue),
  );
}

class ChipStylesApp extends StatelessWidget {
  const ChipStylesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chip styles',
      debugShowCheckedModeBanner: false,
      theme: chipStylesTheme(),
      home: const ChipStylesScreen(),
    );
  }
}

enum ChipVariant { outline, raised, smooth, impact, dashed }

class ChipStylesScreen extends StatelessWidget {
  const ChipStylesScreen({super.key});

  static const Map<ChipVariant, String> _names = {
    ChipVariant.outline: 'Chip Outline',
    ChipVariant.raised: 'Chip Raised',
    ChipVariant.smooth: 'Chip Smooth',
    ChipVariant.impact: 'Chip Impact',
    ChipVariant.dashed: 'Chip Dashed',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chip styles')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final variant in ChipVariant.values) ...[
            ChipRow(variant: variant, name: _names[variant]!),
            const SizedBox(height: 28),
          ],
        ],
      ),
    );
  }
}

class ChipRow extends StatefulWidget {
  const ChipRow({super.key, required this.variant, required this.name});

  final ChipVariant variant;
  final String name;

  @override
  State<ChipRow> createState() => _ChipRowState();
}

class _ChipRowState extends State<ChipRow> {
  bool _selected = true;
  bool _deleted = false;

  Color get _accent {
    switch (widget.variant) {
      case ChipVariant.outline:
        return kTextDark;
      case ChipVariant.raised:
        return kTeal;
      case ChipVariant.smooth:
      case ChipVariant.dashed:
        return kBlue;
      case ChipVariant.impact:
        return kPink;
    }
  }

  Color get _textColor =>
      widget.variant == ChipVariant.smooth ? kBlue : kTextDark;

  @override
  Widget build(BuildContext context) {
    final v = widget.variant;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        StyledChip(
          variant: v,
          child: Text(widget.name, style: TextStyle(color: _textColor)),
        ),
        StyledChip(
          variant: v,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.filter_list,
                size: 18,
                color: v == ChipVariant.raised ? kTeal : _textColor,
              ),
              const SizedBox(width: 8),
              Text('Left Icon', style: TextStyle(color: _textColor)),
            ],
          ),
        ),
        StyledChip(
          variant: v,
          onTap: () => setState(() => _selected = !_selected),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Selected',
                style: TextStyle(
                  color: _selected ? _accent : _textColor,
                  fontWeight: _selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (_selected) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.check,
                  size: 18,
                  color: v == ChipVariant.impact ? Colors.black54 : _accent,
                ),
              ],
            ],
          ),
        ),
        if (_deleted)
          StyledChip(
            variant: v,
            onTap: () => setState(() => _deleted = false),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.undo, size: 18, color: _textColor),
                const SizedBox(width: 6),
                Text('Undo', style: TextStyle(color: _textColor)),
              ],
            ),
          )
        else
          StyledChip(
            variant: v,
            filled: v == ChipVariant.smooth,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  v == ChipVariant.smooth ? 'Onhover' : 'Deletable',
                  style: TextStyle(
                    color: v == ChipVariant.smooth ? Colors.white : _textColor,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _deleted = true),
                  child: Icon(
                    Icons.cancel,
                    size: 18,
                    color: switch (v) {
                      ChipVariant.raised => const Color(0xFFF04438),
                      ChipVariant.smooth => Colors.white,
                      ChipVariant.dashed => kBlue,
                      _ => const Color(0xFF667085),
                    },
                  ),
                ),
              ],
            ),
          ),
        StyledChip(
          variant: v,
          leftPadding: 4,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 12,
                backgroundImage: AssetImage('assets/images/john_doe.jpg'),
              ),
              const SizedBox(width: 8),
              Text('John Doe', style: TextStyle(color: _textColor)),
            ],
          ),
        ),
      ],
    );
  }
}

class StyledChip extends StatelessWidget {
  const StyledChip({
    super.key,
    required this.variant,
    required this.child,
    this.onTap,
    this.filled = false,
    this.leftPadding = 16,
  });

  final ChipVariant variant;
  final Widget child;
  final VoidCallback? onTap;
  final bool filled;
  final double leftPadding;

  static const double _height = 36;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_height / 2);
    final content = Center(
      widthFactor: 1,
      child: Padding(
        padding: EdgeInsets.fromLTRB(leftPadding, 0, 14, 0),
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontSize: 15),
          child: child,
        ),
      ),
    );

    Widget chip;
    switch (variant) {
      case ChipVariant.outline:
        chip = Container(
          height: _height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: radius,
            border: Border.all(color: kGreyBorder),
          ),
          child: content,
        );
      case ChipVariant.raised:
        chip = Container(
          height: _height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: radius,
            boxShadow: const [
              BoxShadow(
                color: Color(0x29000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: content,
        );
      case ChipVariant.smooth:
        chip = Container(
          height: _height,
          decoration: BoxDecoration(
            color: filled ? kBlue : kBlueLight,
            borderRadius: radius,
          ),
          child: content,
        );
      case ChipVariant.impact:
        chip = Container(
          height: _height,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [kPink, kRed]),
            borderRadius: radius,
          ),
          child: Container(
              decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: radius,
            ),
            child: content,
          ),
        );
      case ChipVariant.dashed:
        chip = CustomPaint(
          painter: DashedBorderPainter(color: kBlue, radius: _height / 2),
          child: SizedBox(
            height: _height,
            child: content,
          ),
        );
    }

    if (onTap == null) return chip;
    return GestureDetector(onTap: onTap, child: chip);
  }
}

class DashedBorderPainter extends CustomPainter {
  DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rect = Offset.zero & size;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(radius)));
    const dash = 4.0;
    const gap = 3.0;
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dash),
          paint,
        );
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
