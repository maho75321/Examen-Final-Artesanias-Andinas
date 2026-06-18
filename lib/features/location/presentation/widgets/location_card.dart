import 'package:flutter/material.dart';

import '../../domain/entities/location_entity.dart';

class LocationCard extends StatelessWidget {
  final LocationEntity? location;
  final String? errorMessage;

  const LocationCard({
    super.key,
    this.location,
    this.errorMessage,
  });

  factory LocationCard.error({required String message}) {
    return LocationCard(errorMessage: message);
  }

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      return Card(
        color: Colors.red.shade50,
        margin: const EdgeInsets.all(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final data = location;
    if (data == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.gps_fixed,
                  color: data.isAccurate ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'GPS ${data.isAccurate ? "Preciso" : "Aproximado"}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (!data.isFresh)
                  const Chip(
                    label: Text('Desactualizado'),
                    backgroundColor: Colors.orange,
                  ),
              ],
            ),
            const Divider(),
            _dataRow('Latitud', '${data.latitude.toStringAsFixed(6)} deg'),
            _dataRow('Longitud', '${data.longitude.toStringAsFixed(6)} deg'),
            if (data.accuracy != null)
              _dataRow('Precision', '${data.accuracy!.toStringAsFixed(1)} m'),
            if (data.altitude != null)
              _dataRow('Altitud', '${data.altitude!.toStringAsFixed(0)} m'),
            if (data.speed != null)
              _dataRow(
                'Velocidad',
                '${(data.speed! * 3.6).toStringAsFixed(1)} km/h',
              ),
          ],
        ),
      ),
    );
  }

  Widget _dataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
