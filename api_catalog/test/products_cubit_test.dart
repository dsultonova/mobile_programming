
import 'dart:convert';
import 'dart:io';

import 'package:api_catalog/cubit/products_cubit.dart';
import 'package:api_catalog/cubit/products_state.dart';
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

  blocTest<ProductsCubit, ProductsState>(
    'emits loading and loaded when products load successfully',
    build: () => ProductsCubit(
      ProductApi(
        client: MockClient(
          (request) async => http.Response(responseBody, 200),
        ),
      ),
    ),
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<ProductsLoading>(),
      isA<ProductsLoaded>(),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'emits loading and error when the API request fails',
    build: () => ProductsCubit(
      ProductApi(
        client: MockClient(
          (request) async => http.Response('Server error', 500),
        ),
      ),
    ),
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<ProductsLoading>(),
      isA<ProductsError>(),
    ],
  );
}
