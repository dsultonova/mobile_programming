
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import 'search_event.dart';
import 'search_state.dart';

class ProductsBloc extends Bloc<SearchEvent, SearchState> {
  ProductsBloc(this._api) : super(SearchInitial()) {
    on<SearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: restartable(),
    );
  }

  final ProductApi _api;

  Future<void> _onSearchQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(SearchInitial());
      return;
    }

    emit(SearchLoading());

    try {
      final page = await _api.search(query);
      final products = page.products;

      if (products.isEmpty) {
        emit(SearchEmpty());
      } else {
        emit(SearchLoaded(products));
      }
    } on ApiException catch (e) {
      emit(SearchError(e.message));
    }
  }
}
