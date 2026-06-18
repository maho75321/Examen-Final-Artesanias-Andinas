import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/cotizacion_entity.dart';

class CotizacionCard extends StatelessWidget {
  final CotizacionEntity cotizacion;
  final VoidCallback? onTap;

  const CotizacionCard({
    super.key,
    required this.cotizacion,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: r'US$ ', decimalDigits: 2);
    final soles = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final date = DateFormat('dd/MM/yyyy HH:mm').format(cotizacion.createdAt);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.request_quote, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      cotizacion.resumen,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (cotizacion.tecnica != null)
                Text(
                  cotizacion.tecnica!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (cotizacion.precioEstimadoUsd != null)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(currency.format(cotizacion.precioEstimadoUsd)),
                    ),
                  if (cotizacion.precioEstimadoSoles != null)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(soles.format(cotizacion.precioEstimadoSoles)),
                    ),
                  if (cotizacion.tieneUbicacion)
                    const Chip(
                      visualDensity: VisualDensity.compact,
                      avatar: Icon(Icons.place, size: 16),
                      label: Text('GPS'),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                date,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
