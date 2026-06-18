import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cotizacion_model.dart';

abstract class CotizacionDataSource {
  Future<CotizacionModel> create(CotizacionModel cotizacion);

  Future<CotizacionModel> update(CotizacionModel cotizacion);

  Future<CotizacionModel> getById(String id);

  Future<List<CotizacionModel>> getHistorial({String? userId});

  Future<void> delete(String id);
}

class CotizacionFirestoreDataSource implements CotizacionDataSource {
  final FirebaseFirestore firestore;

  const CotizacionFirestoreDataSource({
    required this.firestore,
  });

  CollectionReference<Map<String, dynamic>> get _collection =>
      firestore.collection('cotizaciones');

  @override
  Future<CotizacionModel> create(CotizacionModel cotizacion) async {
    final doc = cotizacion.id.trim().isEmpty
        ? _collection.doc()
        : _collection.doc(cotizacion.id);

    final model = cotizacion.id == doc.id
        ? cotizacion
        : CotizacionModel.fromEntity(
            cotizacion.copyWith(id: doc.id),
          );

    await doc.set(model.toFirestore());

    return model;
  }

  @override
  Future<void> delete(String id) async {
    await _collection.doc(id).delete();
  }

  @override
  Future<CotizacionModel> getById(String id) async {
    final doc = await _collection.doc(id).get();

    if (!doc.exists) {
      throw StateError('No se encontró la cotización $id');
    }

    return CotizacionModel.fromFirestore(doc);
  }

  @override
  Future<List<CotizacionModel>> getHistorial({String? userId}) async {
    final Query<Map<String, dynamic>> query =
        (userId != null && userId.isNotEmpty)
            ? _collection.where('userId', isEqualTo: userId)
            : _collection;

    final snap = await query.get();

    final historial = snap.docs
        .map((doc) => CotizacionModel.fromFirestore(doc))
        .toList()
      ..sort(
        (a, b) => b.createdAt.compareTo(a.createdAt),
      );

    return historial;
  }

  @override
  Future<CotizacionModel> update(CotizacionModel cotizacion) async {
    await _collection.doc(cotizacion.id).set(
          cotizacion.toFirestore(),
          SetOptions(merge: true),
        );

    return cotizacion;
  }
}