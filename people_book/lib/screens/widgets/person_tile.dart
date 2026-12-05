import 'package:flutter/material.dart';

import '../../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.onTap,
    this.isFavourite = false,
    this.onFavouriteToggle,
    this.note,
  });

  final Person person;
  final VoidCallback onTap;
  final bool isFavourite;
  final VoidCallback? onFavouriteToggle;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final place = '${person.city}, ${person.country} · ${person.nat}';

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 26,
        child: ClipOval(
          child: Image.network(
            person.thumbnail,
            width: 52,
            height: 52,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.person);
            },
          ),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text(
        note == null ? place : '$place\n$note',
        maxLines: note == null ? 1 : 2,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: note != null,
      trailing: onFavouriteToggle == null
          ? null
          : IconButton(
              tooltip: isFavourite
                  ? 'Remove from favourites'
                  : 'Add to favourites',
              icon: Icon(
                isFavourite ? Icons.star : Icons.star_border,
                color: isFavourite ? Colors.amber : null,
              ),
              onPressed: onFavouriteToggle,
            ),
    );
  }
}
