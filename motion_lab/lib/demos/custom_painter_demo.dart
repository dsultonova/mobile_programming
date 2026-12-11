import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Row 6 of the table: a CustomPainter repainted every frame.
/// The painter gets the controller as its `repaint` listenable, so each tick
/// only repaints the canvas: no widget is rebuilt and no setState is called.
class CustomPainterDemo extends StatefulWidget {
  const CustomPainterDemo({super.key});

  @override
  State<CustomPainterDemo> createState() => _CustomPainterDemoState();
}

class _CustomPainterDemoState extends State<CustomPainterDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  double _amplitude = 0.5;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Custom painter')),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              // Own layer: the per-frame repaint stays inside this box, and
              // ripples elsewhere on the page do not repaint the wave.
              child: RepaintBoundary(
                child: CustomPaint(
                  key: const ValueKey('wave-paint'),
                  size: Size.infinite,
                  painter: WavePainter(
                    progress: _controller,
                    amplitude: _amplitude,
                    color: scheme.primary,
                    dotColor: scheme.tertiary,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                const Text('Amplitude'),
                Expanded(
                  child: Slider(
                    value: _amplitude,
                    onChanged: (v) => setState(() => _amplitude = v),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Play / pause',
        onPressed: () => setState(() {
          _controller.isAnimating ? _controller.stop() : _controller.repeat();
        }),
        child: Icon(_controller.isAnimating ? Icons.pause : Icons.play_arrow),
      ),
    );
  }
}

/// Draws a sine wave whose phase follows [progress], plus a dot riding it.
class WavePainter extends CustomPainter {
  WavePainter({
    required this.progress,
    required this.amplitude,
    required this.color,
    required this.dotColor,
  }) : super(repaint: progress); // repaint on every tick, no rebuild

  final Animation<double> progress;
  final double amplitude;
  final Color color;
  final Color dotColor;

  /// Number of paint calls, so a test can check the painter runs per frame.
  static int paintCount = 0;

  double _y(double x, Size size) {
    final phase = progress.value * 2 * math.pi;
    final mid = size.height / 2;
    return mid +
        math.sin(x / size.width * 4 * math.pi - phase) * mid * 0.8 * amplitude;
  }

  @override
  void paint(Canvas canvas, Size size) {
    paintCount++;
    final axis = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, size.height / 2),
        Offset(size.width, size.height / 2), axis);

    final path = Path()..moveTo(0, _y(0, size));
    for (var x = 2.0; x <= size.width; x += 2) {
      path.lineTo(x, _y(x, size));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    final dotX = progress.value * size.width;
    canvas.drawCircle(Offset(dotX, _y(dotX, size)), 10, Paint()..color = dotColor);
  }

  // Ticks are handled by `repaint`; this only covers new widget settings.
  @override
  bool shouldRepaint(WavePainter old) =>
      old.amplitude != amplitude ||
      old.color != color ||
      old.dotColor != dotColor ||
      old.progress != progress;
}
