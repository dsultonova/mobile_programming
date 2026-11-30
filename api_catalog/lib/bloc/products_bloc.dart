
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import 'search_event.dart';
import 'search_state.dart';

class ProductsBloc extends Bloc<SearchEvent, SearchState> {
  ProductsBloc(this._api) : super(const SearchIdle()) {
    on<SearchSubmitted>(
      _onSearchSubmitted,
      transformer: restartable(),
    );

    on<SearchCleared>(
      (event, emit) => emit(const SearchIdle()),
    );
  }

  final ProductApi _api;

  Future<void> _onSearchSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(const SearchIdle());
      return;
    }

    emit(const SearchLoading());

    try {
      final page = await _api.search(query);

      if (page.products.isEmpty) {
        emit(SearchEmpty(query));
      } else {
        emit(SearchResults(page.products));
      }
    } on ApiException catch (e) {
      emit(SearchError(e.message));
    }
  }
}
