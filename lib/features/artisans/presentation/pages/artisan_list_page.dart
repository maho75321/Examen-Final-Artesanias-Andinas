import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../camera/domain/entities/captured_photo_entity.dart';
import '../../domain/entities/artisan_entity.dart';
import '../controllers/artisan_controller.dart';

class ArtisanListPage extends ConsumerWidget {
  const ArtisanListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(artisanProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Artesanos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, ref),
        icon: const Icon(Icons.person_add),
        label: const Text('Agregar'),
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (artisans) => ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: artisans.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final artisan = artisans[index];
            return Card(
              child: ListTile(
                leading: _ArtisanAvatar(artisan: artisan),
                title: Text(artisan.name),
                subtitle: Text('${artisan.title} - ${artisan.community}'),
                trailing: IconButton(
                  icon: const Icon(Icons.add_a_photo),
                  tooltip: 'Agregar foto',
                  onPressed: () => _showPhotoSourceSheet(
                    context,
                    ref,
                    artisan.id,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showPhotoSourceSheet(
    BuildContext context,
    WidgetRef ref,
    int artisanId,
  ) async {
    final source = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Tomar foto'),
                subtitle: const Text('Abrir la camara del dispositivo'),
                onTap: () => Navigator.of(context).pop('camera'),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Seleccionar de galeria'),
                subtitle: const Text('Elegir una foto existente'),
                onTap: () => Navigator.of(context).pop('gallery'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (source == null || !context.mounted) return;

    final photo = await context.push<CapturedPhotoEntity>(
      '/camera?source=$source',
    );

    if (photo == null) return;

    await ref
        .read(artisanProvider.notifier)
        .updateArtisanPhoto(artisanId, photo.localPath);
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final cityController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nuevo Artesano'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: cityController,
              decoration: const InputDecoration(labelText: 'Comunidad'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(artisanProvider.notifier).addArtisan(
                    ArtisanEntity(
                      id: DateTime.now().millisecondsSinceEpoch,
                      name: nameController.text.trim(),
                      community: cityController.text.trim(),
                      specialty: Specialty.textiles,
                      yearsOfExperience: 1,
                      photoUrl: '',
                      biography: '',
                    ),
                  );

              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

class _ArtisanAvatar extends StatelessWidget {
  final ArtisanEntity artisan;

  const _ArtisanAvatar({required this.artisan});

  @override
  Widget build(BuildContext context) {
    final photo = artisan.photoUrl;

    if (photo.isNotEmpty && !photo.startsWith('http')) {
      final file = File(photo);
      if (file.existsSync()) {
        return CircleAvatar(
          radius: 26,
          backgroundImage: FileImage(file),
        );
      }
    }

    if (photo.startsWith('http')) {
      return CircleAvatar(
        radius: 26,
        backgroundImage: CachedNetworkImageProvider(photo),
      );
    }

    return const CircleAvatar(
      radius: 26,
      backgroundColor: Color(0xFF8B4513),
      child: Icon(Icons.person, color: Colors.white),
    );
  }
}
