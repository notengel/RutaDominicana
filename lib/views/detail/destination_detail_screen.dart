import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/destination_detail_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/map_viewmodel.dart';
import '../../viewmodels/review_viewmodel.dart';
import '../review/add_review_screen.dart';
import '../widgets/review_card.dart';
import '../widgets/destination_image.dart';

/// Información de un destino, favoritos y reseñas asociadas.
class DestinationDetailScreen extends StatefulWidget {
  const DestinationDetailScreen({super.key, required this.destinationId});

  final String destinationId;

  @override
  State<DestinationDetailScreen> createState() => _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      context.read<DestinationDetailViewModel>().load(widget.destinationId);
      context.read<ReviewViewModel>().load(widget.destinationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<DestinationDetailViewModel>();
    final reviews = context.watch<ReviewViewModel>();
    final destination = detail.destination;

    return Scaffold(
      appBar: AppBar(title: Text(destination?.title ?? 'Destino')),
      body: detail.isLoading || destination == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (destination.imageUrls.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: DestinationImage(
                        location: destination.imageUrls.first,
                        height: 200,
                        width: double.infinity,
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    destination.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${destination.category}  ·  ★ ${destination.rating.toStringAsFixed(1)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(destination.description),
                  const SizedBox(height: 12),
                  Text(
                    'Coordenadas: ${destination.latitude.toStringAsFixed(4)}, '
                    '${destination.longitude.toStringAsFixed(4)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      await detail.toggleFavorite();
                      if (!context.mounted) return;
                      await context.read<HomeViewModel>().load();
                    },
                    icon: Icon(
                      destination.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                    ),
                    label: Text(
                      destination.isFavorite
                          ? 'Quitar de favoritos'
                          : 'Agregar a favoritos',
                    ),
                  ),
                  const Divider(height: 32),
                  Row(
                    children: <Widget>[
                      Text(
                        'Reseñas',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Text(
                        'Promedio: ${reviews.averageRating.toStringAsFixed(1)}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (reviews.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (reviews.reviews.isEmpty)
                    const Text('Sé el primero en opinar sobre este destino.')
                  else
                    ...reviews.reviews.map(
                      (review) => ReviewCard(review: review),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) =>
                  AddReviewScreen(destinationId: widget.destinationId),
            ),
          );
          if (added == true && context.mounted) {
            await Future.wait<void>([
              context
                  .read<DestinationDetailViewModel>()
                  .load(widget.destinationId),
              context.read<HomeViewModel>().load(),
              context.read<MapViewModel>().load(),
              context.read<FavoritesViewModel>().load(),
            ]);
          }
        },
        tooltip: 'Agregar reseña',
        child: const Icon(Icons.add_comment),
      ),
    );
  }
}
