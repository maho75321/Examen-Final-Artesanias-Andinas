import 'package:flutter/material.dart';

import '../../../location/domain/entities/location_entity.dart';
import '../../../location/presentation/widgets/gps_track_map.dart';

class CotizacionMap extends StatelessWidget {
  final LocationEntity ubicacion;

  const CotizacionMap({
    super.key,
    required this.ubicacion,
  });

  @override
  Widget build(BuildContext context) {
    final accuracy = ubicacion.accuracy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${ubicacion.latitude.toStringAsFixed(6)}, '
                '${ubicacion.longitude.toStringAsFixed(6)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            if (accuracy != null)
              Text(
                '${accuracy.toStringAsFixed(0)} m',
                style: Theme.of(context).textTheme.labelMedium,
              ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 220,
            child: GpsTrackMap(
              currentLocation: ubicacion,
              trackHistory: [ubicacion],
            ),
          ),
        ),
      ],
    );
  }
}
