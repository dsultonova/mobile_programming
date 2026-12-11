import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

/// Row 3 of the table: Material motion patterns from the `animations` package.
/// None of these widgets need a controller from us: each one owns and drives
/// its own.
class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  static const _pages = <Widget>[
    _ContainerTransformPage(key: ValueKey('container')),
    _SharedAxisPage(key: ValueKey('axis')),
    _FadeThroughInfo(key: ValueKey('fade')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pre-canned transitions')),
      // Fade through: switching tabs fades the old page out, then the new in.
      body: PageTransitionSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _pages[_tab],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.crop_square), label: 'Container'),
          NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'Axis'),
          NavigationDestination(icon: Icon(Icons.blur_on), label: 'Fade'),
        ],
      ),
    );
  }
}

/// Container transform: a card grows into a full detail page.
class _ContainerTransformPage extends StatelessWidget {
  const _ContainerTransformPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(12),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: [
        for (var i = 1; i <= 6; i++)
          OpenContainer(
            transitionDuration: const Duration(milliseconds: 500),
            closedShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            closedColor: Theme.of(context).colorScheme.primaryContainer,
            // OpenContainer is tappable by default and draws its own ink, so
            // no InkWell here (it would lose its Material during the flight).
            closedBuilder: (context, _) => KeyedSubtree(
              key: ValueKey('card-$i'),
              child: Center(
                child: Text('Card $i',
                    style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
            openBuilder: (context, close) => Scaffold(
              appBar: AppBar(title: Text('Card $i details')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'The card grew into this page. Press back and it '
                    'shrinks into its spot in the grid again.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Shared axis: steps of a flow slide along the x axis.
class _SharedAxisPage extends StatefulWidget {
  const _SharedAxisPage({super.key});

  @override
  State<_SharedAxisPage> createState() => _SharedAxisPageState();
}

class _SharedAxisPageState extends State<_SharedAxisPage> {
  int _step = 0;
  bool _forward = true;

  void _go(int delta) => setState(() {
        _forward = delta > 0;
        _step = (_step + delta).clamp(0, 2);
      });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageTransitionSwitcher(
            reverse: !_forward,
            transitionBuilder: (child, primary, secondary) =>
                SharedAxisTransition(
              animation: primary,
              secondaryAnimation: secondary,
              transitionType: SharedAxisTransitionType.horizontal,
              child: child,
            ),
            child: Center(
              key: ValueKey(_step),
              child: Text('Step ${_step + 1} of 3',
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                  onPressed: _step > 0 ? () => _go(-1) : null,
                  child: const Text('Back')),
              FilledButton(
                  onPressed: _step < 2 ? () => _go(1) : null,
                  child: const Text('Next')),
            ],
          ),
        ),
      ],
    );
  }
}

class _FadeThroughInfo extends StatelessWidget {
  const _FadeThroughInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Fade through: switching tabs below uses a PageTransitionSwitcher '
          'with FadeThroughTransition. The old page fades out first, then '
          'the new one fades and scales in.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
