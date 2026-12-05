import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({
    super.key,
    required this.person,
  });

  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, favourites) {
        final isFavourite = favourites is FavouritesLoaded &&
            favourites.isFavourite(person.uuid);
        final note =
            favourites is FavouritesLoaded ? favourites.notes[person.uuid] : null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Person details'),
            actions: [
              IconButton(
                tooltip: isFavourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                icon: Icon(
                  isFavourite ? Icons.star : Icons.star_border,
                  color: isFavourite ? Colors.amber : null,
                ),
                onPressed: () =>
                    context.read<FavouritesCubit>().toggle(person),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 75,
                  child: ClipOval(
                    child: Image.network(
                      person.picture,
                      width: 150,
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.person, size: 70),
                    ),
                  ),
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
                if (isFavourite) ...[
                  const Divider(height: 32),
                  _detailRow(
                    Icons.sticky_note_2,
                    'Note',
                    note ?? 'No note yet',
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      icon: const Icon(Icons.edit),
                      label: Text(note == null ? 'Add note' : 'Edit note'),
                      onPressed: () => _editNote(context, note),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editNote(BuildContext context, String? current) async {
    final cubit = context.read<FavouritesCubit>();
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initial: current ?? ''),
    );
    if (result != null) {
      await cubit.updateNote(person.uuid, result);
    }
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

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial});

  final String initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Note'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 200,
        maxLines: 3,
        decoration: const InputDecoration(hintText: 'Write a short note'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
