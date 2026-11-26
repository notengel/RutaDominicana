import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/home_viewmodel.dart';
import '../detail/destination_detail_screen.dart';
import '../widgets/category_chip.dart';
import '../widgets/destination_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();

    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.error != null) {
      return Center(child: Text('Error al cargar destinos: ${viewModel.error}'));
    }

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: viewModel.setSearch,
            decoration: const InputDecoration(
              hintText: 'Buscar destinos...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: viewModel.categories.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category =
                  index == 0 ? null : viewModel.categories[index - 1];
              return CategoryChip(
                label: category ?? 'Todos',
                selected: viewModel.selectedCategory == category,
                onSelected: () => viewModel.setCategory(category),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: viewModel.destinations.isEmpty
              ? const Center(child: Text('No se encontraron destinos.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: viewModel.destinations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final destination = viewModel.destinations[index];
                    return DestinationCard(
                      destination: destination,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DestinationDetailScreen(
                              destinationId: destination.id,
                            ),
                          ),
                        );
                      },
                      onFavorite: () => viewModel.toggleFavorite(destination),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
