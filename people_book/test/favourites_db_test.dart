import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _person(String uuid, String first, String last) => Person(
      uuid: uuid,
      firstName: first,
      lastName: last,
      email: '$first@example.com',
      phone: '000',
      city: 'Leeds',
      country: 'United Kingdom',
      postcode: 'LS1',
      nat: 'GB',
      age: 30,
      thumbnail: 'https://example.com/t.jpg',
      picture: 'https://example.com/p.jpg',
      birthday: DateTime.utc(1995, 5, 17),
      latitude: -69.8246,
      longitude: 41.1234,
      idValue: null,
    );

void main() {
  sqfliteFfiInit();

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test('all() is newest first and adding twice does not duplicate', () async {
    final amelia = _person('u1', 'Amelia', 'Clarke');
    final lucas = _person('u2', 'Lucas', 'Bernard');

    await db.add(amelia, savedAt: DateTime(2026, 1, 1));
    await db.add(lucas, savedAt: DateTime(2026, 1, 2));

    final all = await db.all();
    expect(all.map((p) => p.uuid), ['u2', 'u1']);
    expect(all.last.birthday, DateTime.utc(1995, 5, 17));
    expect(all.last.latitude, -69.8246);
    expect(all.last.idValue, isNull);

    await db.add(amelia, savedAt: DateTime(2026, 1, 3));
    expect(await db.count(), 2);
  });

  test('after remove, isFavourite is false', () async {
    final noah = _person('u3', "O'Brien", 'Walker');

    await db.add(noah);
    expect(await db.isFavourite('u3'), isTrue);
    expect((await db.search("O'Bri")).single.uuid, 'u3');

    await db.updateNote('u3', 'Met at the conference');
    expect((await db.all()).single.note, 'Met at the conference');

    await db.remove('u3');
    expect(await db.isFavourite('u3'), isFalse);
    expect(await db.count(), 0);
  });

  test('upgrading a version 1 database keeps its rows and adds note',
      () async {
    final dir = await Directory.systemTemp.createTemp('people_book_test');
    final path = '${dir.path}/v1.db';

    // Build the database exactly as version 1 left it on a phone.
    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (d, _) async {
          await d.execute('''
            CREATE TABLE favourites (
              uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL,
              last_name TEXT NOT NULL, email TEXT NOT NULL,
              phone TEXT NOT NULL, city TEXT NOT NULL, country TEXT NOT NULL,
              postcode TEXT NOT NULL, nat TEXT NOT NULL, age INTEGER NOT NULL,
              thumbnail TEXT NOT NULL, picture TEXT NOT NULL,
              birthday TEXT NOT NULL, latitude REAL NOT NULL,
              longitude REAL NOT NULL, id_value TEXT,
              saved_at INTEGER NOT NULL
            )''');
          await d.insert('favourites', {
            ..._person('old', 'Emma', 'Jensen').toMap(),
            'saved_at': 1,
          });
        },
      ),
    );
    await v1.close();

    final upgraded = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: path,
    );
    expect(await upgraded.count(), 1);
    await upgraded.updateNote('old', 'Still here');
    expect((await upgraded.all()).single.note, 'Still here');
    await upgraded.close();
    await dir.delete(recursive: true);
  });
}
