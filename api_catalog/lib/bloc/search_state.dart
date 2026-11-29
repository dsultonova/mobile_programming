import '../models/product.dart';

sealed class SearchState {}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  SearchLoaded(this.products);

  final List<Product> products;
}

class SearchEmpty extends SearchState {}

class SearchError extends SearchState {
  SearchError(this.message);

  final String message;
}