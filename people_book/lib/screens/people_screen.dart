import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/people_cubit.dart';
import '../models/person.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';
import 'widgets/person_tile.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({
    super.key,
    required this.onPersonTap,
  });

  final void Function(Person person) onPersonTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FavouritesScreen(onPersonTap: onPersonTap),
                ),
              );
            },
            child: const Text('Favourites'),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
            child: const Text('Settings'),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          return switch (state) {
            PeopleLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            PeopleError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        // No seed given: the stored seed is used again.
                        onPressed: () => context.read<PeopleCubit>().load(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            PeopleLoaded() => _PeopleList(
                state: state,
                onPersonTap: onPersonTap,
              ),
          };
        },
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList({required this.state, required this.onPersonTap});

  final PeopleLoaded state;
  final void Function(Person person) onPersonTap;

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<FavouritesCubit>().state;
    final favouriteIds =
        favourites is FavouritesLoaded ? favourites.uuids : const <String>{};

    return RefreshIndicator(
      onRefresh: () => context.read<PeopleCubit>().refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.people.length + 1,
        itemBuilder: (context, index) {
          if (index == state.people.length) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: state.loadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        onPressed: () =>
                            context.read<PeopleCubit>().loadMore(),
                        child: Text(
                          'Load more (${state.people.length} shown)',
                        ),
                      ),
              ),
            );
          }

          final person = state.people[index];
          return PersonTile(
            person: person,
            onTap: () => onPersonTap(person),
            isFavourite: favouriteIds.contains(person.uuid),
            onFavouriteToggle: () =>
                context.read<FavouritesCubit>().toggle(person),
          );
        },
      ),
    );
  }
}
