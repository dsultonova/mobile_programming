import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  test('throws ApiException when API returns an error body', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({'error': 'down'}),
        200,
      );
    });

    final api = PeopleApi(client: client);

    expect(
      () => api.getPeople(seed: 'lab12'),
      throwsA(isA<ApiException>()),
    );
  });
}