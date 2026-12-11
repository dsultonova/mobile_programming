import 'package:flutter/material.dart';

/// Row 10 of the table: AnimatedList gives every inserted or removed item
/// its own controller. We only tell it *which index* changed.
class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final List<int> _items = [1, 2, 3];
  int _next = 4;

  static const _duration = Duration(milliseconds: 350);

  void _insert() {
    final index = _items.length;
    _items.add(_next++);
    _listKey.currentState!.insertItem(index, duration: _duration);
    setState(() {}); // refresh the item counter in the app bar
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    // The removed item is no longer in _items, so the builder has to
    // draw it from the value we kept.
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildTile(removed, animation, removing: true),
      duration: _duration,
    );
    setState(() {});
  }

  Widget _buildTile(int value, Animation<double> animation,
      {bool removing = false}) {
    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: FadeTransition(
        opacity: animation,
        child: Card(
          key: ValueKey('item-$value'),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: CircleAvatar(child: Text('$value')),
            title: Text('Item $value'),
            trailing: IconButton(
              tooltip: 'Remove item $value',
              icon: const Icon(Icons.delete_outline),
              // A tile that is already leaving must not be removed twice.
              onPressed: removing ? null : () => _remove(_items.indexOf(value)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Animated list (${_items.length})')),
      body: AnimatedList(
        key: _listKey,
        padding: const EdgeInsets.symmetric(vertical: 8),
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) =>
            _buildTile(_items[index], animation),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add item',
        onPressed: _insert,
        child: const Icon(Icons.add),
      ),
    );
  }
}
