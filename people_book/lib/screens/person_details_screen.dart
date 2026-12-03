import 'package:flutter/material.dart';

import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({
    super.key,
    required this.person,
  });

  final Person person;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Person details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 75,
              backgroundImage: NetworkImage(person.picture),
              onBackgroundImageError: (_,_) {},
              child: person.picture.isEmpty
                  ? const Icon(Icons.person, size: 70)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              person.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _detailRow(Icons.email, 'Email', person.email),
            _detailRow(Icons.phone, 'Phone', person.phone),
            _detailRow(
              Icons.location_on,
              'Address',
              '${person.city}, ${person.country}, ${person.postcode}',
            ),
            _detailRow(
              Icons.cake,
              'Birthday',
              '${person.birthday.toLocal().toString().split(' ').first} '
                  '(${person.age} years old)',
            ),
            _detailRow(
              Icons.map,
              'Coordinates',
              '${person.latitude}, ${person.longitude}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}