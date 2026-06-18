import 'package:artesanias_andinas/features/cotizacion/data/datasources/cotizacion_datasource.dart';
import 'package:artesanias_andinas/features/cotizacion/data/models/cotizacion_model.dart';
import 'package:artesanias_andinas/features/cotizacion/data/repositories/cotizacion_repository_impl.dart';
import 'package:artesanias_andinas/features/cotizacion/domain/entities/cotizacion_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CotizacionRepositoryImpl guarda y recupera historial con datasource', () async {
    final dataSource = _FakeCotizacionDataSource();
    final repository = CotizacionRepositoryImpl(dataSource: dataSource);

    final cotizacion = CotizacionEntity(
      id: 'cot-1',
      imagePath: '/tmp/ceramica.jpg',
      imageUrl: '',
      analysisText: 'Tipo: ceramica',
      tipo: TipoArtesania.ceramica,
      createdAt: DateTime(2026, 6, 16),
      userId: 'user-1',
    );

    final saved = await repository.createCotizacion(cotizacion);
    final history = await repository.getHistorial(userId: 'user-1');

    expect(saved.isRight(), isTrue);
    expect(history.isRight(), isTrue);
    history.fold(
      (_) => fail('No debio retornar failure'),
      (items) {
        expect(items, hasLength(1));
        expect(items.first.id, 'cot-1');
      },
    );
  });
}

class _FakeCotizacionDataSource implements CotizacionDataSource {
  final Map<String, CotizacionModel> _storage = {};

  @override
  Future<CotizacionModel> create(CotizacionModel cotizacion) async {
    _storage[cotizacion.id] = cotizacion;
    return cotizacion;
  }

  @override
  Future<void> delete(String id) async {
    _storage.remove(id);
  }

  @override
  Future<CotizacionModel> getById(String id) async {
    return _storage[id]!;
  }

  @override
  Future<List<CotizacionModel>> getHistorial({String? userId}) async {
    return _storage.values
        .where((item) => userId == null || item.userId == userId)
        .toList();
  }

  @override
  Future<CotizacionModel> update(CotizacionModel cotizacion) async {
    _storage[cotizacion.id] = cotizacion;
    return cotizacion;
  }
}
