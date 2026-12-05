import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final fixture = File('test/fixtures/people.json').readAsStringSync();
  late SettingsStore settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'seed': 'lab12'});
    settings = SettingsStore(await SharedPreferences.getInstance());
  });

  blocTest<PeopleCubit, PeopleState>(
    'emits PeopleLoading and PeopleLoaded when load succeeds',
    build: () {
      final mockClient = MockClient((request) async {
        return http.Response(
          fixture,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      return PeopleCubit(PeopleApi(client: mockClient), settings);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<PeopleLoading>(),
      isA<PeopleLoaded>(),
    ],
  );
}
