import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

/// Row 7 of the table: animations drawn in a design tool.
/// Lottie: a JSON file played by our own AnimationController (so we can
/// pause and scrub it). Rive: a .riv file with its own state machine.
class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie / Rive')),
      body: _tab == 0 ? const LottiePanel() : const RivePanel(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.animation), label: 'Lottie'),
          NavigationDestination(icon: Icon(Icons.gesture), label: 'Rive'),
        ],
      ),
    );
  }
}

class LottiePanel extends StatefulWidget {
  const LottiePanel({super.key});

  static const asset = 'assets/lottie/pulse.json';

  @override
  State<LottiePanel> createState() => _LottiePanelState();
}

class _LottiePanelState extends State<LottiePanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _loaded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Lottie.asset(
              LottiePanel.asset,
              controller: _controller,
              width: 240,
              height: 240,
              // The file knows its own length (op / fr = 2 s); copy it to
              // our controller, then start looping.
              onLoaded: (composition) {
                _controller
                  ..duration = composition.duration
                  ..repeat();
                setState(() => _loaded = true);
              },
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Slider(
              value: _controller.value,
              onChanged: _loaded
                  ? (v) {
                      _controller.stop();
                      _controller.value = v; // scrub the Lottie frames
                      setState(() {});
                    }
                  : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: FilledButton.icon(
            onPressed: _loaded
                ? () => setState(() => _controller.isAnimating
                    ? _controller.stop()
                    : _controller.repeat())
                : null,
            icon: Icon(_controller.isAnimating ? Icons.pause : Icons.play_arrow),
            label: Text(_controller.isAnimating ? 'Pause' : 'Play'),
          ),
        ),
      ],
    );
  }
}

class RivePanel extends StatelessWidget {
  const RivePanel({super.key});

  /// Public sample file from the Rive runtime docs (needs internet).
  static const url = 'https://cdn.rive.app/animations/vehicles.riv';

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Expanded(
          child: RiveAnimation.network(
            url,
            fit: BoxFit.contain,
            placeHolder: Center(child: CircularProgressIndicator()),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Rive sample "vehicles.riv" from the Rive docs, loaded over the '
            'network. The animation and its timeline live in the file.',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
