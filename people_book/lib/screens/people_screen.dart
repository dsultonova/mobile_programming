
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../models/person.dart';
import 'person_details_screen.dart';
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Favourites coming in Part 5'),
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
          if (state is PeopleLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is PeopleError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<PeopleCubit>().load();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is PeopleLoaded) {
            return RefreshIndicator(
              onRefresh: () =>
                  context.read<PeopleCubit>().refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  ...state.people.map(
                    (person) => PersonTile(
                      person: person,
                      onTap: () => onPersonTap(person),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: state.loadingMore
                          ? const CircularProgressIndicator()
                          : TextButton(
                              onPressed: () {
                                context
                                    .read<PeopleCubit>()
                                    .loadMore();
                              },
                              child: Text(
                                'Load more (${state.people.length} shown)',
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
