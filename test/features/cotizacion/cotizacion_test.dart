import 'package:artesanias_andinas/features/cotizacion/domain/entities/cotizacion_entity.dart';
import 'package:artesanias_andinas/features/cotizacion/presentation/controllers/cotizacion_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Modulo cotizacion reconoce campos requeridos por el examen', () {
    final parsed = CotizacionParser.parse('''
Tipo: ceramica
Tecnica: burilado
Origen: Ayacucho
Materiales: arcilla
Precio USD: 30
Precio PEN: 110
''');

    final cotizacion = CotizacionEntity(
      id: 'cot-examen',
      imagePath: 'pieza.jpg',
      imageUrl: '',
      analysisText: 'Cotizacion inteligente',
      tipo: parsed.tipo,
      tecnica: parsed.tecnica,
      origen: parsed.origen,
      material: parsed.material,
      precioEstimadoUsd: parsed.precioUsd,
      precioEstimadoSoles: parsed.precioSoles,
      createdAt: DateTime(2026, 6, 16),
    );

    expect(cotizacion.tipo, TipoArtesania.ceramica);
    expect(cotizacion.tecnica, 'burilado');
    expect(cotizacion.origen, 'Ayacucho');
    expect(cotizacion.material, 'arcilla');
    expect(cotizacion.precioEstimadoUsd, 30);
    expect(cotizacion.precioEstimadoSoles, 110);
  });
}
