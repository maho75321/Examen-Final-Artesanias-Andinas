import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../controllers/camera_controller.dart';
import '../widgets/photo_preview_card.dart';

enum CameraInitialAction { none, takePhoto, pickGallery }

class CameraPage extends ConsumerStatefulWidget {
  final CameraInitialAction initialAction;

  const CameraPage({
    super.key,
    this.initialAction = CameraInitialAction.none,
  });

  @override
  ConsumerState<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends ConsumerState<CameraPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      switch (widget.initialAction) {
        case CameraInitialAction.takePhoto:
          ref.read(cameraProvider.notifier).takePhoto();
          break;
        case CameraInitialAction.pickGallery:
          ref.read(cameraProvider.notifier).pickFromGallery();
          break;
        case CameraInitialAction.none:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cameraState = ref.watch(cameraProvider);

    ref.listen<CameraState>(cameraProvider, (_, next) {
      if (next.status == CameraStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage ?? 'Error de camara'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Foto para Artesania')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: cameraState.photo != null
                  ? PhotoPreviewCard(photo: cameraState.photo!)
                  : _EmptyPhotoPlaceholder(
                      isLoading:
                          cameraState.status == CameraStatus.capturing,
                    ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: cameraState.status == CameraStatus.capturing
                  ? null
                  : () => ref.read(cameraProvider.notifier).takePhoto(),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Tomar foto'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: cameraState.status == CameraStatus.capturing
                  ? null
                  : () => ref.read(cameraProvider.notifier).pickFromGallery(),
              icon: const Icon(Icons.photo_library),
              label: const Text('Seleccionar de galeria'),
            ),
            if (cameraState.photo != null) ...[
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(cameraState.photo),
                icon: const Icon(Icons.check),
                label: const Text('Usar esta foto'),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => context.push(
                  '/vision',
                  extra: {
                    'imagePath': cameraState.photo!.localPath,
                    'productContext': null,
                  },
                ),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Analizar con IA'),
                style: FilledButton.styleFrom(backgroundColor: Colors.teal),
              ),
              TextButton(
                onPressed: () => ref.read(cameraProvider.notifier).reset(),
                child: const Text('Volver a intentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyPhotoPlaceholder extends StatelessWidget {
  final bool isLoading;

  const _EmptyPhotoPlaceholder({required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 2),
      ),
      child: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Captura o selecciona una foto',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
      ),
    );
  }
}
