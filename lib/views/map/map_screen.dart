import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../models/destination_model.dart';
import '../../viewmodels/map_viewmodel.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  // Deben coincidir con los valores de Destination.category.
  static const _categories = [
    'Cascadas',
    'Parques Nacionales',
    'Playas',
    'Senderismo',
    'Monumentos',
  ];

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // Pide el GPS al ViewModel y mueve la cámara al punto recibido.
  Future<void> _centerOnUser() async {
    final vm = context.read<MapViewModel>();
    final point = await vm.locateUser();
    if (!mounted) return;
    if (point != null) {
      _mapController.move(point, 13);
    }
    if (vm.errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(vm.errorMessage!)));
    }
  }

  void _onMarkerTap(Destination destination) {
    context.read<MapViewModel>().selectDestination(destination);
    _mapController.move(LatLng(destination.latitude, destination.longitude), 12);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MapViewModel>();
    final selected = vm.selectedDestination;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: MapViewModel.defaultCenter,
              initialZoom: MapViewModel.defaultZoom,
              onTap: (_, _) => vm.selectDestination(null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.ruta_dominicana',
              ),
              MarkerLayer(
                markers: [
                  for (final d in vm.visibleDestinations)
                    Marker(
                      point: LatLng(d.latitude, d.longitude),
                      width: 44,
                      height: 44,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => _onMarkerTap(d),
                        child: Icon(
                          Icons.location_on,
                          size: 44,
                          color: d == selected ? colors.error : colors.primary,
                        ),
                      ),
                    ),
                  if (vm.userLocation != null)
                    Marker(
                      point: vm.userLocation!,
                      width: 22,
                      height: 22,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Chips de categoría arriba del mapa.
          SafeArea(
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(8),
                children: [
                  _chip('Todas', vm.selectedCategory == null,
                      () => vm.filterByCategory(null)),
                  for (final c in _categories)
                    _chip(c, vm.selectedCategory == c,
                        () => vm.filterByCategory(c)),
                ],
              ),
            ),
          ),

          // Botón de centrar GPS, sube cuando aparece la tarjeta.
          Positioned(
            right: 16,
            bottom: selected != null ? 190 : 16,
            child: FloatingActionButton(
              onPressed: vm.isLocating ? null : _centerOnUser,
              child: vm.isLocating
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
            ),
          ),

          // Tarjeta de vista previa; se desliza hacia abajo para cerrarla.
          if (selected != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Dismissible(
                key: ValueKey(selected.id),
                direction: DismissDirection.down,
                onDismissed: (_) => vm.selectDestination(null),
                child: _PreviewCard(
                  destination: selected,
                  distanceKm: vm.distanceToSelectedKm,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.destination, required this.distanceKm});

  final Destination destination;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final images = destination.imageUrls;

    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 96,
                height: 96,
                child: images.isEmpty
                    ? const Icon(Icons.image_not_supported)
                    : CachedNetworkImage(
                        imageUrl: images.first,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) =>
                            const Icon(Icons.broken_image),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(destination.title,
                      style: textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(destination.category, style: textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(destination.rating.toStringAsFixed(1)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    distanceKm == null
                        ? 'Activa tu ubicación para ver la distancia'
                        : '$distanceKm km de ti',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}