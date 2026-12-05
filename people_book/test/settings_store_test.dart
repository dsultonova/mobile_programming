import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('an empty store gives the defaults', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());

    expect(store.darkMode, isFalse);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);

    // No seed saved yet: one is created, saved and then returned again.
    final seed = await store.getSeed();
    expect(seed, isNotEmpty);
    expect(await store.getSeed(), seed);
  });

  test('values written by one store are read back by another', () async {
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setPageSize(50);
    await first.setNationalities(['GB', 'FR', 'NL']);

    final second = SettingsStore(await SharedPreferences.getInstance());

    expect(second.pageSize, 50);
    expect(second.nationalities, ['GB', 'FR', 'NL']);
  });
}
