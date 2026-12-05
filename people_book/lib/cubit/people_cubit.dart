import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../data/settings_store.dart';
import '../models/person.dart';

sealed class PeopleState {
  const PeopleState();
}

final class PeopleLoading extends PeopleState {
  const PeopleLoading();
}

final class PeopleError extends PeopleState {
  const PeopleError(this.message);

  final String message;
}

final class PeopleLoaded extends PeopleState {
  const PeopleLoaded(
    this.people, {
    required this.seed,
    required this.page,
    this.loadingMore = false,
  });

  final List<Person> people;
  final String seed;
  final int page;
  final bool loadingMore;
}

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());

  final PeopleApi _api;
  final SettingsStore _settings;

  /// Loads page 1. Without a seed it uses the stored one, so Retry and a
  /// restart show the same people. Page size and nationalities come from
  /// the user's settings.
  Future<void> load({String? seed}) async {
    emit(const PeopleLoading());

    try {
      final usedSeed = seed ?? await _settings.getSeed();
      final page = await _api.getPeople(
        seed: usedSeed,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );

      if (isClosed) return;

      emit(PeopleLoaded(page.people, seed: usedSeed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed) emit(PeopleError(e.message));
    }
  }

  Future<void> loadMore() async {
    final current = state;

    if (current is! PeopleLoaded || current.loadingMore) return;

    emit(
      PeopleLoaded(
        current.people,
        seed: current.seed,
        page: current.page,
        loadingMore: true,
      ),
    );

    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );

      if (isClosed) return;

      emit(
        PeopleLoaded(
          [...current.people, ...next.people],
          seed: current.seed,
          page: next.page,
        ),
      );
    } on ApiException {
      if (!isClosed) {
        emit(
          PeopleLoaded(
            current.people,
            seed: current.seed,
            page: current.page,
          ),
        );
      }
    }
  }

  /// Pull to refresh: a new seed means new people, and it is saved so the
  /// next app start shows this new list.
  Future<void> refresh() async {
    final newSeed = DateTime.now().millisecondsSinceEpoch.toString();
    await _settings.setSeed(newSeed);
    await load(seed: newSeed);
  }
}
