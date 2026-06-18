import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/captured_photo_entity.dart';
import '../../domain/usecases/pick_from_gallery_usecase.dart';
import '../../domain/usecases/take_photo_usecase.dart';

enum CameraStatus { idle, requesting, capturing, success, error, cancelled }

class CameraState {
  final CameraStatus status;
  final CapturedPhotoEntity? photo;
  final String? errorMessage;

  const CameraState({
    this.status = CameraStatus.idle,
    this.photo,
    this.errorMessage,
  });

  CameraState copyWith({
    CameraStatus? status,
    CapturedPhotoEntity? photo,
    String? errorMessage,
  }) {
    return CameraState(
      status: status ?? this.status,
      photo: photo ?? this.photo,
      errorMessage: errorMessage,
    );
  }
}

class CameraNotifier extends StateNotifier<CameraState> {
  final TakePhotoUseCase _takePhoto;
  final PickFromGalleryUseCase _pickGallery;

  CameraNotifier(
    this._takePhoto,
    this._pickGallery,
  ) : super(const CameraState());

  Future<void> takePhoto() async {
    state = state.copyWith(
      status: CameraStatus.capturing,
      errorMessage: null,
    );

    final result = await _takePhoto(NoParams());
    result.fold(
      (failure) => state = state.copyWith(
        status: failure.message.contains('cancelled')
            ? CameraStatus.cancelled
            : CameraStatus.error,
        errorMessage: failure.message,
      ),
      _acceptPhoto,
    );
  }

  Future<void> pickFromGallery() async {
    state = state.copyWith(
      status: CameraStatus.capturing,
      errorMessage: null,
    );

    final result = await _pickGallery(NoParams());
    result.fold(
      (failure) => state = state.copyWith(
        status: failure.message.contains('cancelled')
            ? CameraStatus.cancelled
            : CameraStatus.error,
        errorMessage: failure.message,
      ),
      _acceptPhoto,
    );
  }

  void reset() => state = const CameraState();

  void _acceptPhoto(CapturedPhotoEntity photo) {
    if (!photo.isWithinSizeLimit) {
      state = state.copyWith(
        status: CameraStatus.error,
        errorMessage: 'La foto supera 5 MB. Intenta con menor resolucion.',
      );
      return;
    }

    state = state.copyWith(
      status: CameraStatus.success,
      photo: photo,
      errorMessage: null,
    );
  }
}

final cameraProvider =
    StateNotifierProvider.autoDispose<CameraNotifier, CameraState>(
  (ref) => CameraNotifier(
    sl<TakePhotoUseCase>(),
    sl<PickFromGalleryUseCase>(),
  ),
);
