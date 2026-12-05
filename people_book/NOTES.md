
# Lab 12 – Notes

## Part 1 – Setup and API

### 1. Why does seed matter?

When we use the same seed, the API returns the same people.
Without a seed, each request generates a different random set.
A seed makes pagination predictable and helps us write repeatable tests.

### 2. JSON structure

- Nested object: `location.coordinates.latitude`
- Value sent as a string: `location.coordinates.latitude`
- Unique identifier: `login.uuid`

### 3. Postcode runtime types

Postcodes can have different runtime types depending on nationality.
Some are integers and others are strings. We should use
`.toString()` to handle both safely.

### 4. Gender filter with seed

The gender parameter filters the returned users.
The seeded request should still return users matching the
requested gender. This should be verified by inspecting the response.

### 5. Why is there no total?

The API does not provide a total number of available people.
Therefore, we cannot calculate the exact number of remaining pages
or know the final page in advance.

## Part 2 – Models and API

### 1. `coordinates.latitude` arrives as `"-69.8246"`

`as double` throws a `TypeError` at runtime (`String is not a subtype of double`),
because a cast does not convert, it only checks the type. The right call is
`double.parse(coordinates['latitude'] as String)`, which is what `Person.fromJson` does.

### 2. Why ignore `login.password` and its hashes?

The model reads only the keys it needs. Every extra key is more code that can break
when the API changes, and sensitive values like passwords should never be copied
into the app's memory, database or logs if we do not need them. We also use `inc=`
so most unused fields are not even sent.

## Part 3 – Cubit

### 1. Retry keeps the seed, refresh changes it

Retry is for "the request failed, try the same thing again": the user expects the
same list they were trying to load, so the seed stays. Pull to refresh means "give
me something new", so a new seed gives a new set of people (and it is saved, so
that new list is also what appears after a restart).

### 2. Why no second request for details?

In Lab 11 the list endpoint returned a short version of each item and the full
object came from `/items/{id}`. randomuser.me returns every field in the list
response and has no "get one person by id" endpoint, so the `Person` we already
have is passed to the details screen.

## Part 4 – shared_preferences

### 1. What belongs in shared_preferences?

| Value | Belongs? | Reason |
|---|---|---|
| Theme (dark mode) | Yes | One small bool setting, read at start-up |
| Login token | No | Stored as plain text, not encrypted; use `flutter_secure_storage` |
| 500 favourite people | No | Structured records we need to search, sort and count: a database job |
| Last seed | Yes | One small String needed to show the same people after a restart |

### 2. Misspelled key in one getter

The compiler does not complain, a key is only a String. The getter reads a key that
was never written, gets `null` and returns the default, so the user sees their
setting "forgotten" after a restart, while the setter keeps writing to the real key.
Using `static const` keys means each key is typed only once.

### 3. Where are the values stored? (Device Explorer)

`/data/data/com.example.people_book/shared_prefs/FlutterSharedPreferences.xml`.
It is an XML file; every key has the prefix `flutter.`, e.g.
`<boolean name="flutter.dark_mode" value="true" />`,
`<long name="flutter.page_size" value="50" />`,
`<string name="flutter.seed">...</string>`.
*(Check this on your own emulator and correct it if it looks different.)*

### 4. Uninstall and reinstall

All settings are gone: the app's private data folder is deleted on uninstall, so the
app starts with the defaults and creates a new seed.

## Part 5 – SQLite

**Birthday column choice (T16):** `birthday TEXT` holding `toIso8601String()`.
SQLite has no date type; ISO-8601 text is readable in App Inspection, sorts in the
right order and keeps the UTC marker. `latitude`/`longitude` are `REAL`, `id_value`
is nullable `TEXT`.

### 1. Search with interpolation and `O'Brien`

`"... WHERE first_name LIKE '%$text%'"` with `O'Brien` produces
`LIKE '%O'Brien%'`: the apostrophe ends the string early and SQLite throws a syntax
error. Worse, a crafted input could change the query (SQL injection). With
`where: 'first_name LIKE ?', whereArgs: ['%O\'Brien%']` the value is sent
separately from the SQL, so it is always treated as data.

### 2. `no such column` after T16

`onCreate` runs only when the database file does not exist. On a phone that already
had the version 1 file, the old table (without the new columns) is still there, and
editing the `CREATE TABLE` text changes nothing. Fixes: (a) uninstall the app / delete
the database file, or (b) raise `version` and add the columns in `onUpgrade` with
`ALTER TABLE`. Only (b) is acceptable for real users, because (a) deletes all their
favourites.

### 3. Why store the whole person and not only the uuid?

The API cannot return one person by id, and with a different seed the person would
never come back. Also the favourites screen must work offline. So the row must hold
everything needed to draw the person.

### 4. `SELECT nat, COUNT(*) FROM favourites GROUP BY nat`

*(Run this in App Inspection on your device and paste your own result here, e.g.)*

```
nat | COUNT(*)
GB  | 2
US  | 1
```

## Checkpoint questions

### 1. One person from the network to the screen and back

1. `PeopleApi.getPeople` (`lib/data/people_api.dart`) sends the GET and receives the
   body as a `String`.
2. `jsonDecode` turns it into a `Map<String, dynamic>`; `PeoplePage.fromJson`
   (`lib/models/people_page.dart`) reads `results`, and `Person.fromJson`
   (`lib/models/person.dart`) flattens each nested map into a `Person`.
3. `PeopleCubit` (`lib/cubit/people_cubit.dart`) emits `PeopleLoaded(List<Person>)`
   and `PeopleScreen` draws a `PersonTile`.
4. Tapping the star calls `FavouritesCubit.toggle` (`lib/cubit/favourites_cubit.dart`),
   which calls `FavouritesDb.add` (`lib/data/favourites_db.dart`): `Person.toMap()`
   gives a flat `Map<String, Object?>` that is inserted as one row.
5. After a restart with no network, `main.dart` opens the database,
   `FavouritesCubit.load` calls `FavouritesDb.all()`, which returns rows
   (`List<Map<String, Object?>>`); `Person.fromMap` turns each into a `Person`, the
   Cubit emits `FavouritesLoaded`, and `FavouritesScreen` draws it.

### 2. Three places for data

- **Network (randomuser.me):** fresh people. Not in prefs/SQLite because they are
  generated on demand and there are endless pages; we only keep the ones the user
  chose.
- **shared_preferences:** dark mode, page size, nationalities, seed. Too small and
  simple for a table, and the network cannot store anything.
- **SQLite:** favourite people. They are structured records we search, sort and
  count, which prefs cannot do, and the API cannot save them for us.

### 3. `seed` and `page` together

The seed fixes which "infinite list" of people we get; `page` picks a slice of it.
The same seed + page always returns the same people, so page 2 really continues
page 1. The app saves the seed so the same list appears after a restart and Retry
loads exactly what failed.

### 4. `onCreate` vs `onUpgrade`

`onCreate` runs only when the database file does not exist yet (first install).
`onUpgrade` runs when an existing file has a lower version than the one in
`openDatabase` (here 1 → 2 adds the `note` column). If the "fix" is to reinstall, the
user loses every favourite and note saved on the phone.

### 5. `?` arguments and constant keys

- `?` + `whereArgs`: values are never part of the SQL text, so a quote in a name
  (`O'Brien`) cannot break the query and user input cannot inject SQL.
- Constant preference keys: the key is written once, so a typo cannot make a getter
  silently read a different key than the setter writes (the setting would seem to
  never be saved).
