import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class DestinationImage extends StatelessWidget {
  const DestinationImage({
    super.key,
    required this.location,
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
  });

  final String location;
  final double width;
  final double height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (location.isEmpty) return _placeholder(context);

    if (location.startsWith('http://') || location.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: location,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, _) => _placeholder(context),
        errorWidget: (_, _, _) => _placeholder(context, broken: true),
      );
    }

    final uri = Uri.tryParse(location);
    final file = uri?.scheme == 'file' ? File.fromUri(uri!) : File(location);
    return Image.file(
      file,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(context, broken: true),
    );
  }

  Widget _placeholder(BuildContext context, {bool broken = false}) {
    return Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        broken ? Icons.broken_image_outlined : Icons.landscape_outlined,
      ),
    );
  }
}
