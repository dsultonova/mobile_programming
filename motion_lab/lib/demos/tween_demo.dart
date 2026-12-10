
import 'dart:math' as math;

import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  final List<MapEntry<String, Curve>> _curves = [
    MapEntry('Linear', Curves.linear),
    MapEntry('Ease In', Curves.easeIn),
    MapEntry('Ease Out Cubic', Curves.easeOutCubic),
    MapEntry('Elastic Out', Curves.elasticOut),
    MapEntry('Bounce Out', Curves.bounceOut),
  ];

  void _run() {
    setState(() {
      _target = _target == 0 ? 1 : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tween Animation'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                begin: Colors.grey,
                end: _target == 0 ? Colors.grey : Colors.teal,
              ),
              duration: const Duration(seconds: 1),
              builder: (context, color, child) {
                return Container(
                  width: 220,
                  height: 180,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: child,
                );
              },
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: _target,
                ),
                duration: const Duration(seconds: 1),
                curve: _curve,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(value * 160 - 80, 0),
                    child: Transform.rotate(
                      angle: value * 2 * math.pi,
                      child: child,
                    ),
                  );
                },
                child: const Center(
                  child: FlutterLogo(size: 80),
                ),
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'Choose an animation curve:',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 8),

            DropdownButton<Curve>(
              value: _curve,
              items: _curves.map((entry) {
                return DropdownMenuItem<Curve>(
                  value: entry.value,
                  child: Text(entry.key),
                );
              }).toList(),
              onChanged: (curve) {
                if (curve != null) {
                  setState(() {
                    _curve = curve;
                  });
                }
              },
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _run,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Animate'),
            ),
          ],
        ),
      ),
    );
  }
}
