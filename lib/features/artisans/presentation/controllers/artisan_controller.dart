import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/artisan_photo_local_datasource.dart';
import '../../domain/entities/artisan_entity.dart';
import '../../domain/usecases/get_artisans_usecase.dart';
import '../../../../core/di/injection_container.dart';

final artisanProvider =
    StateNotifierProvider<ArtisanController, AsyncValue<List<ArtisanEntity>>>(
  (ref) => ArtisanController(
    sl<GetArtisansUseCase>(),
    sl<ArtisanPhotoLocalDataSource>(),
  ),
);

class ArtisanController extends StateNotifier<AsyncValue<List<ArtisanEntity>>> {
  final GetArtisansUseCase getArtisans;
  final ArtisanPhotoLocalDataSource photoLocalDataSource;

  ArtisanController(
    this.getArtisans,
    this.photoLocalDataSource,
  ) : super(const AsyncLoading()) {
    loadArtisans();
  }

  List<ArtisanEntity> _localArtisans = [];

  Future<void> loadArtisans() async {
    final result = await getArtisans(NoParams());

    await result.fold(
      (failure) async {
        state = AsyncError(failure.message, StackTrace.current);
      },
      (data) async {
        final photoPaths = await photoLocalDataSource.loadPhotoPaths();
        _localArtisans = data.map((artisan) {
          final path = photoPaths[artisan.id];
          return path == null ? artisan : artisan.copyWith(photoUrl: path);
        }).toList();
        state = AsyncData(_localArtisans);
      },
    );
  }

  // 🔥 NUEVO MÉTODO
  void addArtisan(ArtisanEntity artisan) {
    _localArtisans = [..._localArtisans, artisan];
    state = AsyncData(_localArtisans);
  }

  Future<void> updateArtisanPhoto(int artisanId, String photoPath) async {
    await photoLocalDataSource.savePhotoPath(artisanId, photoPath);

    _localArtisans = _localArtisans.map((artisan) {
      if (artisan.id != artisanId) return artisan;
      return artisan.copyWith(photoUrl: photoPath);
    }).toList();

    state = AsyncData(_localArtisans);
  }
}
