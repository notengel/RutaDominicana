import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/destination_model.dart';
import '../../viewmodels/map_viewmodel.dart';
import '../detail/destination_detail_screen.dart';

/// Vista de mapa interactivo estilo Airbnb con marcadores tipo pill,
/// hoja deslizable con el listado de lugares y sincronización bidireccional.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const double _minSheetSize = 0.12;
  static const double _initialSheetSize = 0.36;
  static const double _maxSheetSize = 0.88;
  static const double _listItemEstimatedExtent = 104.0;

  final MapController _mapController = MapController();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  ScrollController? _sheetScrollController;
  double _sheetExtent = _initialSheetSize;

  @override
  void dispose() {
    _mapController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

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

  void _animateSheetTo(double size) {
    if (!_sheetController.isAttached) return;
    _sheetController.animateTo(
      size,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _scrollListToDestination(Destination destination, List<Destination> items) {
    final controller = _sheetScrollController;
    if (controller == null || !controller.hasClients) return;
    final index = items.indexWhere((d) => d.id == destination.id);
    if (index < 0) return;

    final targetOffset = (index * _listItemEstimatedExtent)
        .clamp(0.0, controller.position.maxScrollExtent);
    controller.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _onMarkerTap(Destination destination, List<Destination> items) {
    context.read<MapViewModel>().selectDestination(destination);
    _mapController.move(LatLng(destination.latitude, destination.longitude), 12);
    _animateSheetTo(_minSheetSize);
    _scrollListToDestination(destination, items);
  }

  void _onListItemTap(Destination destination, Destination? currentSelected) {
    final alreadySelected = currentSelected?.id == destination.id;
    if (alreadySelected) {
      _openDetail(destination);
      return;
    }

    context.read<MapViewModel>().selectDestination(destination);
    _mapController.move(LatLng(destination.latitude, destination.longitude), 12);
    if (_sheetExtent > 0.55) {
      _animateSheetTo(_initialSheetSize);
    }
  }

  void _openDetail(Destination destination) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DestinationDetailScreen(destinationId: destination.id),
      ),
    );
  }

  String _formatLocationLabel(Destination destination, double? distanceKm) {
    if (distanceKm != null) {
      return '${destination.category} · $distanceKm km';
    }
    return '${destination.category} · '
        '${destination.latitude.toStringAsFixed(2)}, '
        '${destination.longitude.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MapViewModel>();
    final destinations = vm.visibleDestinations;
    final selected = vm.selectedDestination;

    if (vm.isLoading && destinations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Ordenar marcadores para dibujar el seleccionado encima de los demás.
    final orderedMarkers = <Destination>[
      ...destinations.where((d) => d.id != selected?.id),
      if (selected != null && destinations.any((d) => d.id == selected.id))
        selected,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final showFloatingPreview = selected != null && _sheetExtent <= 0.24;
        final sheetPixelHeight = constraints.maxHeight * _sheetExtent;

        return Stack(
          fit: StackFit.expand,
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
                  userAgentPackageName: 'ruta_dominicana',
                ),
                MarkerLayer(
                  markers: [
                    for (final d in orderedMarkers)
                      Marker(
                        point: LatLng(d.latitude, d.longitude),
                        width: d.id == selected?.id ? 190 : 82,
                        height: 44,
                        alignment: Alignment.center,
                        child: Center(
                          child: _MapPinPill(
                            destination: d,
                            isSelected: d.id == selected?.id,
                            onTap: () => _onMarkerTap(d, destinations),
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
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            // Filtros de categoría flotantes arriba del mapa.
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _CategoryPillChip(
                      label: 'Todas',
                      selected: vm.selectedCategory == null,
                      onTap: () => vm.filterByCategory(null),
                    ),
                    for (final c in AppConstants.categories)
                      _CategoryPillChip(
                        label: c,
                        selected: vm.selectedCategory == c,
                        onTap: () => vm.filterByCategory(c),
                      ),
                  ],
                ),
              ),
            ),

            // Botón de centrar en ubicación del usuario.
            Positioned(
              top: 60,
              right: 12,
              child: FloatingActionButton.small(
                heroTag: 'map_center_user_fab',
                tooltip: 'Mi ubicación',
                onPressed: vm.isLocating ? null : _centerOnUser,
                child: vm.isLocating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
              ),
            ),

            // Hoja deslizable estilo Airbnb con el listado sincronizado.
            NotificationListener<DraggableScrollableNotification>(
              onNotification: (notification) {
                if ((notification.extent - _sheetExtent).abs() > 0.01) {
                  setState(() => _sheetExtent = notification.extent);
                }
                return false;
              },
              child: DraggableScrollableSheet(
                controller: _sheetController,
                initialChildSize: _initialSheetSize,
                minChildSize: _minSheetSize,
                maxChildSize: _maxSheetSize,
                snap: true,
                snapSizes: const [
                  _minSheetSize,
                  _initialSheetSize,
                  _maxSheetSize,
                ],
                builder: (context, scrollController) {
                  _sheetScrollController = scrollController;
                  return _DestinationsBottomSheet(
                    scrollController: scrollController,
                    destinations: destinations,
                    selectedId: selected?.id,
                    selectedCategory: vm.selectedCategory,
                    errorMessage: vm.errorMessage,
                    locationLabelBuilder: (d) =>
                        _formatLocationLabel(d, vm.distanceToKm(d)),
                    onItemTap: (d) => _onListItemTap(d, selected),
                    onOpenDetail: _openDetail,
                  );
                },
              ),
            ),

            // Tarjeta flotante compacta al tocar un marcador en el mapa.
            if (showFloatingPreview)
              Positioned(
                left: 14,
                right: 14,
                bottom: sheetPixelHeight + 12,
                child: Dismissible(
                  key: ValueKey('preview-${selected.id}'),
                  direction: DismissDirection.down,
                  onDismissed: (_) => vm.selectDestination(null),
                  child: _FloatingPreviewCard(
                    destination: selected,
                    locationLabel: _formatLocationLabel(
                      selected,
                      vm.distanceToSelectedKm,
                    ),
                    onTap: () => _openDetail(selected),
                    onClose: () => vm.selectDestination(null),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CategoryPillChip extends StatelessWidget {
  const _CategoryPillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(20),
        color: selected ? colors.primary : colors.surface,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? colors.onPrimary : colors.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPinPill extends StatelessWidget {
  const _MapPinPill({
    required this.destination,
    required this.isSelected,
    required this.onTap,
  });

  final Destination destination;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bgColor = isSelected ? colors.primary : colors.surface;
    final fgColor = isSelected ? colors.onPrimary : colors.onSurface;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 10 : 8,
          vertical: isSelected ? 6 : 5,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? colors.onPrimary.withValues(alpha: 0.4)
                : colors.outlineVariant,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.30 : 0.18),
              blurRadius: isSelected ? 8 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star,
              size: 14,
              color: isSelected ? colors.onPrimary : Colors.amber.shade700,
            ),
            const SizedBox(width: 3),
            Text(
              destination.rating.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fgColor,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  destination.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DestinationsBottomSheet extends StatelessWidget {
  const _DestinationsBottomSheet({
    required this.scrollController,
    required this.destinations,
    required this.selectedId,
    required this.selectedCategory,
    required this.errorMessage,
    required this.locationLabelBuilder,
    required this.onItemTap,
    required this.onOpenDetail,
  });

  final ScrollController scrollController;
  final List<Destination> destinations;
  final String? selectedId;
  final String? selectedCategory;
  final String? errorMessage;
  final String Function(Destination) locationLabelBuilder;
  final ValueChanged<Destination> onItemTap;
  final ValueChanged<Destination> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final countText = destinations.length == 1
        ? '1 lugar encontrado'
        : '${destinations.length} lugares en el mapa';

    return Material(
      elevation: 12,
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedCategory == null
                              ? countText
                              : '$countText · $selectedCategory',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
              ],
            ),
          ),
          if (destinations.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    errorMessage ?? 'No hay destinos para esta categoría.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              sliver: SliverList.separated(
                itemCount: destinations.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final destination = destinations[index];
                  final isSelected = destination.id == selectedId;
                  return _SheetDestinationTile(
                    destination: destination,
                    locationLabel: locationLabelBuilder(destination),
                    isSelected: isSelected,
                    onTap: () => onItemTap(destination),
                    onOpenDetail: () => onOpenDetail(destination),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SheetDestinationTile extends StatelessWidget {
  const _SheetDestinationTile({
    required this.destination,
    required this.locationLabel,
    required this.isSelected,
    required this.onTap,
    required this.onOpenDetail,
  });

  final Destination destination;
  final String locationLabel;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: isSelected ? 3 : 0.5,
      color: isSelected
          ? colors.primaryContainer.withValues(alpha: 0.45)
          : colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected ? colors.primary : colors.outlineVariant,
          width: isSelected ? 1.5 : 0.6,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _DestinationThumb(imageUrls: destination.imageUrls, size: 72),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      locationLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.star, size: 15, color: Colors.amber.shade700),
                        const SizedBox(width: 4),
                        Text(
                          destination.rating.toStringAsFixed(1),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ver detalle',
                onPressed: onOpenDetail,
                icon: const Icon(Icons.arrow_forward_ios, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingPreviewCard extends StatelessWidget {
  const _FloatingPreviewCard({
    required this.destination,
    required this.locationLabel,
    required this.onTap,
    required this.onClose,
  });

  final Destination destination;
  final String locationLabel;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _DestinationThumb(imageUrls: destination.imageUrls, size: 84),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            destination.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        InkWell(
                          onTap: onClose,
                          borderRadius: BorderRadius.circular(12),
                          child: const Padding(
                            padding: EdgeInsets.all(2),
                            child: Icon(Icons.close, size: 18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            locationLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.star, size: 16, color: Colors.amber.shade700),
                        const SizedBox(width: 4),
                        Text(
                          destination.rating.toStringAsFixed(1),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Ver detalle',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: colors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DestinationThumb extends StatelessWidget {
  const _DestinationThumb({required this.imageUrls, required this.size});

  final List<String> imageUrls;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: size,
        height: size,
        child: imageUrls.isEmpty
            ? Container(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.landscape_outlined),
              )
            : CachedNetworkImage(
                imageUrl: imageUrls.first,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                errorWidget: (_, _, _) => Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.broken_image_outlined),
                ),
              ),
      ),
    );
  }
}
