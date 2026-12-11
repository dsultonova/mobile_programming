import 'package:flutter/material.dart';

/// Row 8 of the table: a shared element (Hero) flies between two routes.
/// The flight runs on the route's own transition controller.
class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = <Color>[
    Colors.teal,
    Colors.indigo,
    Colors.deepOrange,
    Colors.pink,
    Colors.amber,
    Colors.green,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: colors.length,
        itemBuilder: (context, i) => Card(
          child: ListTile(
            leading: Hero(
              tag: 'swatch-$i',
              child: _Swatch(color: colors[i], size: 48),
            ),
            title: Text('Colour ${i + 1}'),
            subtitle: const Text('Tap to open'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => HeroDetail(index: i, color: colors[i]),
            )),
          ),
        ),
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({super.key, required this.index, required this.color});

  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Colour ${index + 1}')),
      body: Column(
        children: [
          Hero(
            tag: 'swatch-$index',
            child: _Swatch(color: color, size: 240),
          ),
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'The square flew here from the list. Press back to fly it home.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      margin: EdgeInsets.all(size > 100 ? 24 : 0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size / 6),
      ),
    );
  }
}
