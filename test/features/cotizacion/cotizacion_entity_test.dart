import 'package:artesanias_andinas/features/cotizacion/domain/entities/cotizacion_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CotizacionEntity expone resumen, precio y ubicacion correctamente', () {
    final entity = CotizacionEntity(
      id: 'cot-1',
      imagePath: '/tmp/manta.jpg',
      imageUrl: '',
      analysisText: 'Analisis de una manta andina',
      tipo: TipoArtesania.textil,
      tecnica: 'Tejido en telar',
      origen: 'Cusco',
      material: 'Lana de alpaca',
      precioEstimadoUsd: 50,
      precioEstimadoSoles: 185,
      createdAt: DateTime(2026, 6, 16),
    );

    expect(entity.tienePrecio, isTrue);
    expect(entity.tieneUbicacion, isFalse);
    expect(entity.resumen, 'textil - Cusco');
    expect(entity.props, contains(TipoArtesania.textil));
  });
}
