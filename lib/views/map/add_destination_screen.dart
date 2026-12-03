import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/destination_model.dart';
import '../../services/local_storage_service.dart';
import '../../viewmodels/map_viewmodel.dart';

class AddDestinationScreen extends StatefulWidget {
  const AddDestinationScreen({super.key});

  @override
  State<AddDestinationScreen> createState() => _AddDestinationScreenState();
}

class _AddDestinationScreenState extends State<AddDestinationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _imagePicker = ImagePicker();

  String _category = AppConstants.categories.first;
  XFile? _image;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _chooseImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar una foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() {
          _image = image;
          _errorMessage = null;
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = 'No se pudo abrir la imagen: $error');
    }
  }

  Future<void> _chooseCoordinates() async {
    final latitude = double.tryParse(_latitudeController.text.trim());
    final longitude = double.tryParse(_longitudeController.text.trim());
    final initialCenter =
        latitude != null &&
            longitude != null &&
            latitude >= -90 &&
            latitude <= 90 &&
            longitude >= -180 &&
            longitude <= 180
        ? LatLng(latitude, longitude)
        : MapViewModel.defaultCenter;

    final point = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => CoordinatePickerScreen(initialCenter: initialCenter),
      ),
    );
    if (point == null || !mounted) return;
    setState(() {
      _latitudeController.text = point.latitude.toStringAsFixed(6);
      _longitudeController.text = point.longitude.toStringAsFixed(6);
    });
  }

  String? _validateCoordinate(String? value, {required bool latitude}) {
    final coordinate = double.tryParse(value?.trim() ?? '');
    if (coordinate == null || !coordinate.isFinite) {
      return 'Ingresa una coordenada válida';
    }
    final minimum = latitude ? -90 : -180;
    final maximum = latitude ? 90 : 180;
    if (coordinate < minimum || coordinate > maximum) {
      return latitude
          ? 'La latitud debe estar entre -90 y 90'
          : 'La longitud debe estar entre -180 y 180';
    }
    return null;
  }

  Future<String> _saveImagePermanently(XFile image) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final imageDirectory = Directory(
      p.join(appDirectory.path, 'destination_images'),
    );
    await imageDirectory.create(recursive: true);

    final extension = p.extension(image.path);
    final fileName = '${LocalStorageService.generateId()}$extension';
    final savedFile = await File(image.path)
        .copy(p.join(imageDirectory.path, fileName));
    return savedFile.path;
  }

  Future<void> _saveDestination() async {
    if (!_formKey.currentState!.validate()) return;
    final image = _image;
    if (image == null) {
      setState(() => _errorMessage = 'Selecciona una imagen para el lugar.');
      return;
    }

    final mapViewModel = context.read<MapViewModel>();
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      final imagePath = await _saveImagePermanently(image);
      final destination = Destination(
        id: LocalStorageService.generateId(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        imageUrls: [imagePath],
        latitude: double.parse(_latitudeController.text.trim()),
        longitude: double.parse(_longitudeController.text.trim()),
      );
      await mapViewModel.addDestination(destination);
      if (!mounted) return;
      Navigator.of(context).pop(destination);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = 'No se pudo guardar el lugar: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar lugar')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Nombre del lugar',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Ingresa el nombre del lugar'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final category in AppConstants.categories)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Ingresa una descripción'
                  : null,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _chooseCoordinates,
              icon: const Icon(Icons.map_outlined),
              label: const Text('Elegir punto en el mapa'),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latitudeController,
                    decoration: const InputDecoration(
                      labelText: 'Latitud',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    validator: (value) =>
                        _validateCoordinate(value, latitude: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _longitudeController,
                    decoration: const InputDecoration(
                      labelText: 'Longitud',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    validator: (value) =>
                        _validateCoordinate(value, latitude: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isSaving ? null : _chooseImage,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_image == null ? 'Agregar imagen' : 'Cambiar imagen'),
            ),
            if (_image != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_image!.path),
                  height: 190,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveDestination,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_location_alt_outlined),
              label: Text(_isSaving ? 'Guardando...' : 'Guardar lugar'),
            ),
          ],
        ),
      ),
    );
  }
}

class CoordinatePickerScreen extends StatefulWidget {
  const CoordinatePickerScreen({super.key, required this.initialCenter});

  final LatLng initialCenter;

  @override
  State<CoordinatePickerScreen> createState() => _CoordinatePickerScreenState();
}

class _CoordinatePickerScreenState extends State<CoordinatePickerScreen> {
  LatLng? _selectedPoint;

  @override
  Widget build(BuildContext context) {
    final selectedPoint = _selectedPoint;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar ubicación'),
        actions: [
          TextButton(
            onPressed: selectedPoint == null
                ? null
                : () => Navigator.of(context).pop(selectedPoint),
            child: const Text('Usar punto'),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: widget.initialCenter,
              initialZoom: 8,
              onTap: (_, point) => setState(() => _selectedPoint = point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'ruta_dominicana',
              ),
              if (selectedPoint != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: selectedPoint,
                      width: 40,
                      height: 48,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 42,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  selectedPoint == null
                      ? 'Toca el mapa para elegir el punto del lugar.'
                      : 'Lat: ${selectedPoint.latitude.toStringAsFixed(6)}  ·  '
                            'Lon: ${selectedPoint.longitude.toStringAsFixed(6)}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
