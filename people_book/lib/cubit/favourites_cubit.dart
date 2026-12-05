import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);

  final String message;
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.count,
    this.query = '',
    this.notes = const {},
  });

  /// What the favourites screen shows: all favourites, or the search result.
  final List<Person> people;

  /// Every favourite uuid, so a star can be drawn anywhere in the app.
  final Set<String> uuids;

  /// From SELECT COUNT(*), not people.length.
  final int count;

  final String query;

  /// uuid -> note, for every favourite that has one.
  final Map<String, String> notes;

  bool isFavourite(String uuid) => uuids.contains(uuid);
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;

  String get _query {
    final current = state;
    return current is FavouritesLoaded ? current.query : '';
  }

  Future<void> load() => _reload(_query);

  Future<void> search(String text) => _reload(text);

  Future<void> toggle(Person person) async {
    await _guard(() async {
      if (await _db.isFavourite(person.uuid)) {
        await _db.remove(person.uuid);
      } else {
        await _db.add(person);
      }
    });
    await _reload(_query);
  }

  Future<void> remove(String uuid) async {
    await _guard(() => _db.remove(uuid));
    await _reload(_query);
  }

  Future<void> updateNote(String uuid, String? note) async {
    await _guard(() => _db.updateNote(uuid, note));
    await _reload(_query);
  }

  Future<void> _reload(String query) async {
    await _guard(() async {
      final all = await _db.all();
      final visible = query.trim().isEmpty ? all : await _db.search(query);
      final count = await _db.count();
      if (isClosed) return;
      emit(
        FavouritesLoaded(
          people: visible,
          uuids: {for (final p in all) p.uuid},
          count: count,
          query: query,
          notes: {
            for (final p in all)
              if (p.note != null) p.uuid: p.note!,
          },
        ),
      );
    });
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on Exception catch (e) {
      if (!isClosed) emit(FavouritesError('Could not read favourites: $e'));
    }
  }
}
