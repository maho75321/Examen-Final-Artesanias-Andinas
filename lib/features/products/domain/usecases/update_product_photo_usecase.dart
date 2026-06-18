import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/product_repository.dart';

class UpdateProductPhotoParams {
  final int productId;
  final String imagePath;

  const UpdateProductPhotoParams({
    required this.productId,
    required this.imagePath,
  });
}

class UpdateProductPhotoUseCase
    implements UseCase<void, UpdateProductPhotoParams> {
  final ProductRepository repository;

  const UpdateProductPhotoUseCase({required this.repository});

  @override
  Future<Either<Failure, void>> call(UpdateProductPhotoParams params) {
    return repository.updateProductImage(
      params.productId,
      params.imagePath,
    );
  }
}
