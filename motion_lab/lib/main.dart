import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

import 'demos/animated_list_demo.dart';
import 'demos/explicit_demo.dart';
import 'demos/hero_demo.dart';
import 'demos/implicit_demo.dart';
import 'demos/physics_demo.dart';
import 'demos/precanned_demo.dart';
import 'demos/staggered_demo.dart';
import 'demos/tween_demo.dart';

void main() {
  timeDilation = 1.0; // try 5.0: everything runs 5x slower
  runApp(const MotionLabApp());
}

class MotionLabApp extends StatelessWidget {
  const MotionLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motion Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const HomeScreen(),
    );
  }
}

class Demo {
  const Demo(this.title, this.description, this.icon, this.builder);

  final String title;
  final String description;
  final IconData icon;
  final WidgetBuilder builder;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final demos = <Demo>[
    Demo('1 · Tween', 'Tween + Curve between two values', Icons.swap_horiz,
        (_) => const TweenDemo()),
    Demo('2 · Physics', 'Spring and gravity simulations',
        Icons.sports_basketball, (_) => const PhysicsDemo()),
    Demo('3 · Pre-canned', 'Material motion from the animations package',
        Icons.auto_awesome, (_) => const PrecannedDemo()),
    Demo('4 · Implicit', 'AnimatedContainer, AnimatedOpacity, ...',
        Icons.opacity, (_) => const ImplicitDemo()),
    Demo('5 · Explicit', 'AnimationController: forward, reverse, scrub',
        Icons.tune, (_) => const ExplicitDemo()),
    Demo('6 · Custom', 'CustomPainter repainted every frame', Icons.brush,
        (_) => const DemoPlaceholder('6 · Custom')),
    Demo('7 · Lottie / Rive', 'Animations drawn in a design tool',
        Icons.animation, (_) => const DemoPlaceholder('7 · Lottie / Rive')),
    Demo('8 · Shared element', 'Hero flights between routes',
        Icons.flight_takeoff, (_) => const HeroDemo()),
    Demo('9 · Staggered', 'Several Intervals on one controller',
        Icons.stacked_bar_chart, (_) => const StaggeredDemo()),
    Demo('10 · Animated list', 'Items animate in and out', Icons.list,
        (_) => const AnimatedListDemo()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Motion Lab',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final d in demos)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(child: Icon(d.icon)),
                title: Text(d.title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(d.description),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: d.builder)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Stand-in for demos that later parts of the lab will replace.
class DemoPlaceholder extends StatelessWidget {
  const DemoPlaceholder(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('Coming in a later part of the lab.')),
    );
  }
}
