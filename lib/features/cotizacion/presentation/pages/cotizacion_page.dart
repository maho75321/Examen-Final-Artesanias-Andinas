import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/firebase_providers.dart';
import '../controllers/cotizacion_controller.dart';
import '../widgets/cotizacion_card.dart';
import '../widgets/cotizacion_map.dart';

class CotizacionPage extends ConsumerStatefulWidget {
  const CotizacionPage({super.key});

  @override
  ConsumerState<CotizacionPage> createState() => _CotizacionPageState();
}

class _CotizacionPageState extends ConsumerState<CotizacionPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(cotizacionProvider.notifier);
      final userId = ref.read(currentUserIdProvider);
      notifier.verificarBiometria();
      notifier.cargarHistorial(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cotizacionProvider);
    final userId = ref.watch(currentUserIdProvider);

    ref.listen<CotizacionState>(cotizacionProvider, (previous, next) {
      final error = next.error;
      if (error != null && error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () => ref.read(cotizacionProvider.notifier).clearError(),
            ),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cotizar Artesania'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial',
            onPressed: () => _showHistorial(context, state),
          ),
        ],
      ),
      body: _buildBody(context, state, userId),
      floatingActionButton: state.isAuthenticated
          ? FloatingActionButton.extended(
              onPressed: state.isAnalyzing || state.isLoading
                  ? null
                  : () => ref
                      .read(cotizacionProvider.notifier)
                      .iniciarCotizacion(CotizacionAction.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Nueva'),
            )
          : null,
    );
  }

  Widget _buildBody(
    BuildContext context,
    CotizacionState state,
    String userId,
  ) {
    if (state.isLoading && !state.isAuthenticated && state.analysisResult == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!state.isAuthenticated) {
      return _BiometricGate(
        onUnlock: () => ref.read(cotizacionProvider.notifier).verificarBiometria(),
      );
    }

    if (state.isAnalyzing) {
      return _AnalyzingView(
        imagePath: state.imagePath,
        analysisResult: state.analysisResult,
      );
    }

    if (state.analysisResult != null && state.analysisResult!.trim().isNotEmpty) {
      return _ResultView(
        state: state,
        userId: userId,
      );
    }

    return _EmptyCotizacionView(
      onCamera: () => ref
          .read(cotizacionProvider.notifier)
          .iniciarCotizacion(CotizacionAction.camera),
      onGallery: () => ref
          .read(cotizacionProvider.notifier)
          .iniciarCotizacion(CotizacionAction.gallery),
    );
  }

  void _showHistorial(BuildContext context, CotizacionState state) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final historial = ref.watch(cotizacionProvider).historial;

        return SafeArea(
          child: historial.isEmpty
              ? const Center(child: Text('Sin cotizaciones guardadas'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: historial.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) => CotizacionCard(
                    cotizacion: historial[index],
                  ),
                ),
        );
      },
    );
  }
}

class _BiometricGate extends StatelessWidget {
  final VoidCallback onUnlock;

  const _BiometricGate({
    required this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fingerprint, size: 72),
            const SizedBox(height: 16),
            Text(
              'Cotizacion protegida',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onUnlock,
              icon: const Icon(Icons.lock_open),
              label: const Text('Verificar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCotizacionView extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  const _EmptyCotizacionView({
    required this.onCamera,
    required this.onGallery,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.request_quote, size: 72),
            const SizedBox(height: 16),
            Text(
              'Cotizar artesania andina',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: onCamera,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camara'),
                ),
                OutlinedButton.icon(
                  onPressed: onGallery,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeria'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyzingView extends StatelessWidget {
  final String? imagePath;
  final String? analysisResult;

  const _AnalyzingView({
    this.imagePath,
    this.analysisResult,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (imagePath != null && File(imagePath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(imagePath!),
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 16),
          const LinearProgressIndicator(),
          const SizedBox(height: 16),
          if (analysisResult != null && analysisResult!.trim().isNotEmpty)
            MarkdownBody(data: analysisResult!),
        ],
      ),
    );
  }
}

class _ResultView extends ConsumerStatefulWidget {
  final CotizacionState state;
  final String userId;

  const _ResultView({
    required this.state,
    required this.userId,
  });

  @override
  ConsumerState<_ResultView> createState() => _ResultViewState();
}

class _ResultViewState extends ConsumerState<_ResultView> {
  final _questionController = TextEditingController();

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cotizacion = state.cotizacion;
    final imagePath = state.imagePath;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (imagePath != null && File(imagePath).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(imagePath),
                height: 240,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 12),
          if (cotizacion != null) CotizacionCard(cotizacion: cotizacion),
          const SizedBox(height: 12),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: MarkdownBody(data: state.analysisResult ?? ''),
            ),
          ),
          if (state.ubicacion != null) ...[
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: CotizacionMap(ubicacion: state.ubicacion!),
              ),
            ),
          ],
          const SizedBox(height: 12),
          _TupacPanel(
            controller: _questionController,
            state: state,
            onSend: () {
              final text = _questionController.text;
              _questionController.clear();
              ref.read(cotizacionProvider.notifier).preguntarATupac(text);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: state.isAnalyzing
                      ? null
                      : () => ref
                          .read(cotizacionProvider.notifier)
                          .iniciarCotizacion(CotizacionAction.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeria'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: state.isSaving
                      ? null
                      : () => ref
                          .read(cotizacionProvider.notifier)
                          .guardarCotizacion(widget.userId),
                  icon: state.isSaving
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: const Text('Guardar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TupacPanel extends StatelessWidget {
  final TextEditingController controller;
  final CotizacionState state;
  final VoidCallback onSend;

  const _TupacPanel({
    required this.controller,
    required this.state,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Tupac',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (state.chatMessages.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: state.chatMessages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final message = state.chatMessages[index];
                    return Align(
                      alignment: message.fromUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: message.fromUser
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            message.text.isEmpty && message.isStreaming
                                ? '...'
                                : message.text,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Pregunta sobre la pieza',
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: state.isLoading ? null : onSend,
                  icon: const Icon(Icons.send),
                  tooltip: 'Enviar',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
