import 'package:flutter/material.dart';

import '../../models/review_model.dart';

/// Tarjeta con la opinión de un usuario y su calificación.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            review.userName.isEmpty ? '?' : review.userName[0].toUpperCase(),
          ),
        ),
        title: Text(review.userName),
        subtitle: Text(review.comment),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('${review.rating}/5'),
            Text(
              '${review.date.day}/${review.date.month}/${review.date.year}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
