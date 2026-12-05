import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import 'widgets/person_tile.dart';

/// Reads only from the local database, so it works in airplane mode.
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key, required this.onPersonTap});

  final void Function(Person person) onPersonTap;

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  late final TextEditingController _search;

  /// Rows swiped away but not yet gone from the state: a dismissed
  /// Dismissible must leave the tree at once.
  final Set<String> _dismissed = {};

  @override
  void initState() {
    super.initState();
    final state = context.read<FavouritesCubit>().state;
    _search = TextEditingController(
      text: state is FavouritesLoaded ? state.query : '',
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: BlocBuilder<FavouritesCubit, FavouritesState>(
        builder: (context, state) {
          return switch (state) {
            FavouritesLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            FavouritesError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () =>
                            context.read<FavouritesCubit>().load(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            FavouritesLoaded() => _buildLoaded(context, state),
          };
        },
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, FavouritesLoaded state) {
    final people =
        state.people.where((p) => !_dismissed.contains(p.uuid)).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search by first or last name',
              border: const OutlineInputBorder(),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _search.clear();
                        context.read<FavouritesCubit>().search('');
                      },
                    ),
            ),
            onChanged: (text) => context.read<FavouritesCubit>().search(text),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              state.query.isEmpty
                  ? '${state.count} favourites'
                  : '${people.length} of ${state.count} favourites match',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ),
        Expanded(
          child: people.isEmpty
              ? Center(
                  child: Text(
                    state.count == 0
                        ? 'No favourites yet.\nTap the star next to a person.'
                        : 'Nobody matches "${state.query}".',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: people.length,
                  itemBuilder: (context, index) {
                    final person = people[index];
                    return Dismissible(
                      key: ValueKey(person.uuid),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Theme.of(context).colorScheme.error,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Icon(
                          Icons.delete,
                          color: Theme.of(context).colorScheme.onError,
                        ),
                      ),
                      onDismissed: (_) {
                        setState(() => _dismissed.add(person.uuid));
                        context
                            .read<FavouritesCubit>()
                            .remove(person.uuid)
                            .whenComplete(() {
                          if (mounted) {
                            setState(() => _dismissed.remove(person.uuid));
                          }
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${person.fullName} removed'),
                          ),
                        );
                      },
                      child: PersonTile(
                        person: person,
                        note: state.notes[person.uuid],
                        onTap: () => widget.onPersonTap(person),
                        isFavourite: true,
                        onFavouriteToggle: () =>
                            context.read<FavouritesCubit>().toggle(person),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
