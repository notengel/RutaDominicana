import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/favorites_viewmodel.dart';
import '../detail/destination_detail_screen.dart';

/// Destinos favoritos y lista personalizada "Mis próximos destinos".
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FavoritesViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<FavoritesViewModel>();

    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.error != null) {
      return Center(
        child: Text('Error al cargar tus viajes: ${viewModel.error}'),
      );
    }

    final tripIds = viewModel.tripList?.destinationIds ?? const <String>[];
    final tripDestinations = viewModel.favorites
        .where((destination) => tripIds.contains(destination.id))
        .toList(growable: false);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: <Widget>[
              const Icon(Icons.luggage_outlined),
              const SizedBox(width: 8),
              Text(
                'Mis próximos destinos',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        if (tripDestinations.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Agrega destinos favoritos a tu lista de viajes.'),
          )
        else
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: tripDestinations.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final destination = tripDestinations[index];
                return ActionChip(
                  label: Text(destination.title),
                  onPressed: () =>
                      viewModel.toggleTripListDestination(destination.id),
                );
              },
            ),
          ),
        const Divider(height: 24),
        Expanded(
          child: viewModel.favorites.isEmpty
              ? const Center(child: Text('Aún no tienes destinos favoritos.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: viewModel.favorites.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final destination = viewModel.favorites[index];
                    final added = viewModel.isInTripList(destination.id);
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.place_outlined),
                        title: Text(destination.title),
                        subtitle: Text(destination.category),
                        trailing: IconButton(
                          icon: Icon(
                            added
                                ? Icons.check_circle
                                : Icons.add_circle_outline,
                          ),
                          tooltip: added
                              ? 'Quitar de mi lista'
                              : 'Agregar a mi lista',
                          onPressed: () => viewModel
                              .toggleTripListDestination(destination.id),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DestinationDetailScreen(
                                destinationId: destination.id,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
