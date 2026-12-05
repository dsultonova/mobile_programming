import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/person.dart';
import 'package:people_book/models/people_page.dart';

void main() {
  group('PeoplePage model', () {
    test('parses the fixture with three people', () {
      final file = File('test/fixtures/people.json');
      final json = jsonDecode(file.readAsStringSync())
          as Map<String, dynamic>;

      final page = PeoplePage.fromJson(json);

      expect(page.people.length, 3);
      expect(page.people.first, isA<Person>());
      expect(page.seed, isA<String>());
      expect(page.page, isA<int>());

      for (final person in page.people) {
        expect(person.postcode, isA<String>());
        expect(person.latitude, isA<double>());
        expect(person.longitude, isA<double>());
      }
    });

    test('handles integer postcode and null id value', () {
      final personJson = <String, dynamic>{
        'login': {'uuid': 'test-uuid'},
        'name': {'first': 'Test', 'last': 'Person'},
        'email': 'test@example.com',
        'phone': '123456',
        'location': {
          'city': 'Tashkent',
          'country': 'Uzbekistan',
          'postcode': 12345,
          'coordinates': {
            'latitude': '-69.8246',
            'longitude': '41.1234',
          },
        },
        'nat': 'UZ',
        'dob': {
          'age': 22,
          'date': '2004-01-01T00:00:00.000Z',
        },
        'picture': {
          'thumbnail': 'https://example.com/thumb.jpg',
          'large': 'https://example.com/large.jpg',
        },
        'id': {'value': null},
      };

      final person = Person.fromJson(personJson);

      expect(person.postcode, '12345');
      expect(person.idValue, isNull);
    });
  });
}