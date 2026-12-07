import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class PGImage extends StatelessWidget {
  final String source;
  final double? height;
  final double? width;
  final BoxFit fit;

  const PGImage({
    super.key,
    required this.source,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (source.startsWith('data:image/')) {
      final commaIndex = source.indexOf(',');
      if (commaIndex != -1) {
        try {
          final Uint8List bytes = base64Decode(
            source.substring(commaIndex + 1),
          );
          return Image.memory(
            bytes,
            height: height,
            width: width,
            fit: fit,
            errorBuilder: (_, _, _) => _placeholder(context),
          );
        } catch (_) {
          return _placeholder(context);
        }
      }
    }

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: source,
        height: height,
        width: width,
        fit: fit,
        placeholder: (_, _) => SizedBox(
          height: height,
          width: width,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        errorWidget: (_, _, _) => _placeholder(context),
      );
    }

    return _placeholder(context);
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      height: height,
      width: width,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.apartment_rounded,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
