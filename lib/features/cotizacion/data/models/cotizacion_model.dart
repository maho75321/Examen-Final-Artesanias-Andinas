import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../location/domain/entities/location_entity.dart';
import '../../domain/entities/cotizacion_entity.dart';

class CotizacionModel extends CotizacionEntity {
  const CotizacionModel({
    required super.id,
    required super.imagePath,
    required super.imageUrl,
    required super.analysisText,
    super.tipo,
    super.tecnica,
    super.origen,
    super.material,
    super.precioEstimadoUsd,
    super.precioEstimadoSoles,
    super.ubicacion,
    required super.createdAt,
    super.esPublica,
    super.userId,
  });

  factory CotizacionModel.fromEntity(CotizacionEntity entity) {
    return CotizacionModel(
      id: entity.id,
      imagePath: entity.imagePath,
      imageUrl: entity.imageUrl,
      analysisText: entity.analysisText,
      tipo: entity.tipo,
      tecnica: entity.tecnica,
      origen: entity.origen,
      material: entity.material,
      precioEstimadoUsd: entity.precioEstimadoUsd,
      precioEstimadoSoles: entity.precioEstimadoSoles,
      ubicacion: entity.ubicacion,
      createdAt: entity.createdAt,
      esPublica: entity.esPublica,
      userId: entity.userId,
    );
  }

  factory CotizacionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return CotizacionModel.fromMap(
      id: doc.id,
      data: data,
    );
  }

  factory CotizacionModel.fromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final createdAt = data['createdAt'];
    final latitud = (data['latitud'] as num?)?.toDouble();
    final longitud = (data['longitud'] as num?)?.toDouble();

    return CotizacionModel(
      id: id,
      imagePath: data['imagePath'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      analysisText: data['analysisText'] as String? ?? '',
      tipo: _parseTipo(data['tipo'] as String?),
      tecnica: data['tecnica'] as String?,
      origen: data['origen'] as String?,
      material: data['material'] as String?,
      precioEstimadoUsd: (data['precioEstimadoUsd'] as num?)?.toDouble(),
      precioEstimadoSoles:
          (data['precioEstimadoSoles'] as num?)?.toDouble(),
      ubicacion: latitud != null && longitud != null
          ? LocationEntity(
              latitude: latitud,
              longitude: longitud,
              accuracy: (data['accuracy'] as num?)?.toDouble(),
              altitude: (data['altitude'] as num?)?.toDouble(),
              speed: (data['speed'] as num?)?.toDouble(),
              timestamp: _parseDate(data['locationTimestamp']),
            )
          : null,
      createdAt: createdAt is Timestamp
          ? createdAt.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
      esPublica: data['esPublica'] as bool? ?? true,
      userId: data['userId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    final location = ubicacion;

    return {
      'id': id,
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'analysisText': analysisText,
      'tipo': tipo?.name,
      'tecnica': tecnica,
      'origen': origen,
      'material': material,
      'precioEstimadoUsd': precioEstimadoUsd,
      'precioEstimadoSoles': precioEstimadoSoles,
      'latitud': location?.latitude,
      'longitud': location?.longitude,
      'accuracy': location?.accuracy,
      'altitude': location?.altitude,
      'speed': location?.speed,
      'locationTimestamp': location == null
          ? null
          : Timestamp.fromDate(location.timestamp),
      'createdAt': Timestamp.fromDate(createdAt),
      'esPublica': esPublica,
      if (userId != null && userId!.isNotEmpty) 'userId': userId,
    };
  }

  static TipoArtesania? _parseTipo(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final normalized = value.trim().toLowerCase();
    for (final tipo in TipoArtesania.values) {
      if (tipo.name == normalized) return tipo;
    }
    return TipoArtesania.otro;
  }

  static DateTime _parseDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
