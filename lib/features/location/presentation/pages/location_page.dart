import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/location_entity.dart';
import '../controllers/location_controller.dart';
import '../widgets/gps_track_map.dart';
import '../widgets/location_card.dart';

class LocationPage extends ConsumerStatefulWidget {
  const LocationPage({super.key});

  @override
  ConsumerState<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends ConsumerState<LocationPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationPermProvider.notifier).checkAndRequest();
    });
  }

  @override
  Widget build(BuildContext context) {
    final permStatus = ref.watch(locationPermProvider);
    final currentLoc = ref.watch(currentLocationProvider);
    final streamedLoc = ref.watch(locationStreamProvider);
    final history = ref.watch(locationHistoryProvider);

    ref.listen<AsyncValue<LocationEntity>>(locationStreamProvider, (_, next) {
      next.whenData((location) {
        ref.read(locationHistoryProvider.notifier).update(
              (list) => [...list, location],
            );
      });
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS Artesanos Andinos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'Centrar mapa',
            onPressed: () {
              ref.read(currentLocationProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body: _buildBody(
        permStatus: permStatus,
        currentLoc: currentLoc,
        streamedLoc: streamedLoc,
        history: history,
      ),
    );
  }

  Widget _buildBody({
    required LocationPermStatus permStatus,
    required AsyncValue<LocationEntity?> currentLoc,
    required AsyncValue<LocationEntity> streamedLoc,
    required List<LocationEntity> history,
  }) {
    if (permStatus == LocationPermStatus.requesting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (permStatus == LocationPermStatus.initial) {
      return const Center(child: Text('Inicializando GPS...'));
    }

    if (!permStatus.canUseLocation) {
      return _PermissionDeniedWidget(
        status: permStatus,
        onRetry: () => ref.read(locationPermProvider.notifier).checkAndRequest(),
        onOpenSettings: () =>
            ref.read(locationPermProvider.notifier).openSettings(),
      );
    }

    return Column(
      children: [
        currentLoc.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => LocationCard.error(message: error.toString()),
          data: (location) => location == null
              ? const SizedBox.shrink()
              : LocationCard(location: location),
        ),
        Expanded(
          child: GpsTrackMap(
            currentLocation: streamedLoc.valueOrNull ?? currentLoc.valueOrNull,
            trackHistory: history,
          ),
        ),
      ],
    );
  }
}

class _PermissionDeniedWidget extends StatelessWidget {
  final LocationPermStatus status;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  const _PermissionDeniedWidget({
    required this.status,
    required this.onRetry,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final isPermanent = status == LocationPermStatus.permanentlyDenied;
    final isRestricted = status == LocationPermStatus.restricted;
    final message = isPermanent
        ? 'Permiso denegado permanentemente. Habilitalo desde Configuracion.'
        : isRestricted
            ? 'El acceso a ubicacion esta restringido en este dispositivo.'
            : 'Necesitamos acceso a tu ubicacion para mostrar artesanos cercanos.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: isPermanent ? onOpenSettings : onRetry,
              icon: Icon(isPermanent ? Icons.settings : Icons.refresh),
              label: Text(
                isPermanent ? 'Abrir Configuracion' : 'Intentar de nuevo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
