import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/cotizacion_entity.dart';

abstract class CotizacionRepository {
  Future<Either<Failure, CotizacionEntity>> createCotizacion(
    CotizacionEntity cotizacion,
  );

  Future<Either<Failure, CotizacionEntity>> updateCotizacion(
    CotizacionEntity cotizacion,
  );

  Future<Either<Failure, List<CotizacionEntity>>> getHistorial({
    String? userId,
  });

  Future<Either<Failure, CotizacionEntity>> getCotizacion(String id);

  Future<Either<Failure, Unit>> deleteCotizacion(String id);
}
