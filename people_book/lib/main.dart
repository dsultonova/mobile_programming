import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'models/person.dart';
import 'models/settings.dart';
import 'screens/people_screen.dart';
import 'screens/person_details_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Open every local store once, before the first frame.
  final prefs = await SharedPreferences.getInstance();
  final settingsStore = SettingsStore(prefs);
  final favouritesDb = await FavouritesDb.open();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PeopleApi>(
          create: (_) => PeopleApi(),
        ),
        RepositoryProvider<SettingsStore>.value(value: settingsStore),
        RepositoryProvider<FavouritesDb>.value(value: favouritesDb),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>(
            create: (context) => SettingsCubit(context.read<SettingsStore>()),
          ),
          BlocProvider<PeopleCubit>(
            create: (context) => PeopleCubit(
              context.read<PeopleApi>(),
              context.read<SettingsStore>(),
            )..load(),
          ),
          BlocProvider<FavouritesCubit>(
            create: (context) =>
                FavouritesCubit(context.read<FavouritesDb>())..load(),
          ),
        ],
        child: const MainApp(),
      ),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, Settings>(
      builder: (context, settings) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'People Book',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: const HomeScreen(),
        );
      },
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
    // When a setting that shapes the list changes, load it again.
    // A dark-mode switch alone does not refetch people.
    return BlocListener<SettingsCubit, Settings>(
      listenWhen: (previous, current) =>
          previous.darkMode == current.darkMode ||
          previous.pageSize != current.pageSize ||
          !listEquals(previous.nationalities, current.nationalities),
      listener: (context, _) => context.read<PeopleCubit>().load(),
      child: PeopleScreen(
        onPersonTap: (person) => _openDetails(context, person),
      ),
    );
  }
}
