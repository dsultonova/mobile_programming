
import 'dart:convert';
import 'dart:io';

import 'package:api_catalog/bloc/products_bloc.dart';
import 'package:api_catalog/bloc/search_event.dart';
import 'package:api_catalog/bloc/search_state.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final fixture = jsonDecode(
    File('test/fixtures/product.json').readAsStringSync(),
  );

  final responseBody = jsonEncode({
    'products': [fixture],
    'total': 1,
    'skip': 0,
    'limit': 20,
  });

  blocTest<ProductsBloc, SearchState>(
    'searching for phone emits loading then results',
    build: () => ProductsBloc(
      ProductApi(
        client: MockClient(
          (request) async => http.Response(responseBody, 200),
        ),
      ),
    ),
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchResults>(),
    ],
  );

  blocTest<ProductsBloc, SearchState>(
    'submitting an empty query emits SearchIdle only',
    build: () => ProductsBloc(
      ProductApi(
        client: MockClient(
          (request) async => throw Exception('Request should not happen'),
        ),
      ),
    ),
    act: (bloc) => bloc.add(const SearchSubmitted(' ')),
    expect: () => [
      isA<SearchIdle>(),
    ],
  );
}
