
import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Implicit Animations'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: _big ? 220 : 100,
                height: _big ? 220 : 100,
                decoration: BoxDecoration(
                  color: _big ? Colors.teal : Colors.orange,
                  borderRadius: BorderRadius.circular(_big ? 48 : 8),
                ),
              ),
              const SizedBox(height: 24),

              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: const Text(
                  'Hello, motion!',
                  style: TextStyle(fontSize: 20),
                ),
              ),

              const SizedBox(height: 24),

              AnimatedPadding(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                padding: EdgeInsets.all(_big ? 24 : 4),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 600),
                  alignment:
                      _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 600),
                    style: TextStyle(
                      fontSize: _big ? 24 : 16,
                      color: _big ? Colors.teal : Colors.deepOrange,
                      fontWeight:
                          _big ? FontWeight.bold : FontWeight.normal,
                    ),
                    child: const Text('Watch me move!'),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text('Animated Counter'),

              const SizedBox(height: 8),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: animation,
                      child: child,
                    ),
                  );
                },
                child: Text(
                  '$_count',
                  key: ValueKey<int>(_count),
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _count--;
                      });
                    },
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _count++;
                      });
                    },
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _big = !_big;
          });
        },
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
