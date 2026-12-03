import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/people_cubit.dart';
import 'data/people_api.dart';
import 'models/person.dart';
import 'screens/people_screen.dart';
import 'screens/person_details_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => PeopleApi(),
      child: BlocProvider(
        create: (context) =>
            PeopleCubit(context.read<PeopleApi>())..load(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'People Book',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
            ),
            useMaterial3: true,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openDetails(BuildContext context, Person person) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PersonDetailsScreen(person: person),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PeopleScreen(
      onPersonTap: (person) => _openDetails(context, person),
    );
  }
}