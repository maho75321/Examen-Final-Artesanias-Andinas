import 'package:equatable/equatable.dart';

import '../../../location/domain/entities/location_entity.dart';

enum TipoArtesania {
  textil,
  ceramica,
  joyeria,
  tallado,
  orfebreria,
  otro,
}

class CotizacionEntity extends Equatable {
  final String id;
  final String imagePath;
  final String imageUrl;
  final String analysisText;
  final TipoArtesania? tipo;
  final String? tecnica;
  final String? origen;
  final String? material;
  final double? precioEstimadoUsd;
  final double? precioEstimadoSoles;
  final LocationEntity? ubicacion;
  final DateTime createdAt;
  final bool esPublica;
  final String? userId;

  const CotizacionEntity({
    required this.id,
    required this.imagePath,
    required this.imageUrl,
    required this.analysisText,
    this.tipo,
    this.tecnica,
    this.origen,
    this.material,
    this.precioEstimadoUsd,
    this.precioEstimadoSoles,
    this.ubicacion,
    required this.createdAt,
    this.esPublica = true,
    this.userId,
  });

  bool get tieneUbicacion => ubicacion != null;

  bool get tienePrecio =>
      precioEstimadoUsd != null || precioEstimadoSoles != null;

  String get resumen {
    final tipoText = tipo == null ? 'Artesania' : tipo!.name;
    return '$tipoText - ${origen ?? 'Origen por confirmar'}';
  }

  CotizacionEntity copyWith({
    String? id,
    String? imagePath,
    String? imageUrl,
    String? analysisText,
    TipoArtesania? tipo,
    String? tecnica,
    String? origen,
    String? material,
    double? precioEstimadoUsd,
    double? precioEstimadoSoles,
    LocationEntity? ubicacion,
    DateTime? createdAt,
    bool? esPublica,
    String? userId,
  }) {
    return CotizacionEntity(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      analysisText: analysisText ?? this.analysisText,
      tipo: tipo ?? this.tipo,
      tecnica: tecnica ?? this.tecnica,
      origen: origen ?? this.origen,
      material: material ?? this.material,
      precioEstimadoUsd: precioEstimadoUsd ?? this.precioEstimadoUsd,
      precioEstimadoSoles:
          precioEstimadoSoles ?? this.precioEstimadoSoles,
      ubicacion: ubicacion ?? this.ubicacion,
      createdAt: createdAt ?? this.createdAt,
      esPublica: esPublica ?? this.esPublica,
      userId: userId ?? this.userId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        imagePath,
        imageUrl,
        analysisText,
        tipo,
        tecnica,
        origen,
        material,
        precioEstimadoUsd,
        precioEstimadoSoles,
        ubicacion,
        createdAt,
        esPublica,
        userId,
      ];
}
