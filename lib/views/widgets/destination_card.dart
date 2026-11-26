import 'package:flutter/material.dart';

import '../../models/destination_model.dart';

/// Tarjeta de destino con imagen, categoría, calificación y favorito.
class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
    required this.onFavorite,
  });

  final Destination destination;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: destination.imageUrls.isEmpty
              ? const SizedBox(
                  width: 64,
                  height: 64,
                  child: Icon(Icons.landscape),
                )
              : Image.network(
                  destination.imageUrls.first,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    width: 64,
                    height: 64,
                    child: Icon(Icons.broken_image_outlined),
                  ),
                ),
        ),
        title: Text(destination.title),
        subtitle: Text(
          '${destination.category}  ·  ★ ${destination.rating.toStringAsFixed(1)}',
        ),
        onTap: onTap,
        trailing: IconButton(
          icon: Icon(
            destination.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: destination.isFavorite ? Colors.red : null,
          ),
          onPressed: onFavorite,
          tooltip: destination.isFavorite
              ? 'Quitar de favoritos'
              : 'Agregar a favoritos',
        ),
      ),
    );
  }
}
