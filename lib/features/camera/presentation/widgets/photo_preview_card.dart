import 'dart:io';

import 'package:flutter/material.dart';

import '../../domain/entities/captured_photo_entity.dart';

class PhotoPreviewCard extends StatelessWidget {
  final CapturedPhotoEntity photo;

  const PhotoPreviewCard({
    super.key,
    required this.photo,
  });

  @override
  Widget build(BuildContext context) {
    final sizeKb = (photo.fileSizeBytes / 1024).toStringAsFixed(1);

    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(photo.localPath),
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.brown.shade100,
                child: const Icon(Icons.broken_image, size: 64),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              label: Text('$sizeKb KB'),
              backgroundColor: photo.isWithinSizeLimit
                  ? Colors.green.shade50
                  : Colors.red.shade50,
            ),
            Chip(
              label: Text(
                photo.source == PhotoSource.camera ? 'Camara' : 'Galeria',
              ),
            ),
            if (!photo.isWithinSizeLimit)
              const Chip(
                label: Text('Muy grande'),
                backgroundColor: Color(0xFFFFE0E0),
              ),
          ],
        ),
      ],
    );
  }
}
