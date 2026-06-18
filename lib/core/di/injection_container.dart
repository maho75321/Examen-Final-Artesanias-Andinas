import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';

import '../database/app_database.dart';
import '../network/dio_client.dart';
import '../permissions/permission_service.dart';
import '../sync/sync_service.dart';

// AUTH
import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/auth/data/datasources/biometric_datasource.dart';
import '../../features/auth/data/repositories/firebase_auth_repository_impl.dart';
import '../../features/auth/domain/repositories/firebase_auth_repository.dart';
import '../../features/auth/domain/usecases/authenticate_biometric_usecase.dart';
import '../../features/auth/domain/usecases/firebase_auth_usecases.dart';

// CAMERA
import '../../features/camera/data/datasources/camera_datasource.dart';
import '../../features/camera/data/repositories/camera_repository_impl.dart';
import '../../features/camera/domain/repositories/camera_repository.dart';
import '../../features/camera/domain/usecases/pick_from_gallery_usecase.dart';
import '../../features/camera/domain/usecases/take_photo_usecase.dart';

// PRODUCTS
import '../../features/products/data/datasources/product_local_datasource.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/get_product_detail_usecase.dart';
import '../../features/products/domain/usecases/get_products_usecase.dart';
import '../../features/products/domain/usecases/search_products_usecase.dart';
import '../../features/products/domain/usecases/update_product_photo_usecase.dart';

// ARTISANS
import '../../features/artisans/data/datasources/artisan_remote_datasource.dart';
import '../../features/artisans/data/datasources/artisan_photo_local_datasource.dart';
import '../../features/artisans/data/repositories/artisan_repository_impl.dart';
import '../../features/artisans/domain/repositories/artisan_repository.dart';
import '../../features/artisans/domain/usecases/get_artisans_usecase.dart';

// FAVORITES
import '../../features/favorites/data/datasources/favorite_local_datasource.dart';
import '../../features/favorites/data/repositories/favorite_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorite_repository.dart';
import '../../features/favorites/domain/usecases/add_favorite_usecase.dart';
import '../../features/favorites/domain/usecases/get_favorites_usecase.dart';

// LOCATION
import '../../features/location/data/datasources/location_datasource.dart';
import '../../features/location/data/repositories/location_repository_impl.dart';
import '../../features/location/domain/repositories/location_repository.dart';
import '../../features/location/domain/usecases/get_current_location_usecase.dart';
import '../../features/location/domain/usecases/watch_location_usecase.dart';

// AI CHAT
import '../../features/ai_chat/data/datasources/gemini_datasource.dart';
import '../../features/ai_chat/data/repositories/ai_chat_repository_impl.dart';
import '../../features/ai_chat/domain/repositories/ai_chat_repository.dart';
import '../../features/ai_chat/domain/usecases/get_chat_history_usecase.dart';
import '../../features/ai_chat/domain/usecases/save_chat_message_usecase.dart';
import '../../features/ai_chat/domain/usecases/send_message_usecase.dart';

// VISION ANALYSIS
import '../../features/vision_analysis/data/datasources/vision_datasource.dart';
import '../../features/vision_analysis/data/repositories/image_analysis_repository_impl.dart';
import '../../features/vision_analysis/domain/repositories/image_analysis_repository.dart';
import '../../features/vision_analysis/domain/usecases/analyze_image_usecase.dart';
import '../../features/vision_analysis/domain/usecases/ask_about_image_usecase.dart';

// COTIZACION
import '../../features/cotizacion/data/datasources/cotizacion_datasource.dart';
import '../../features/cotizacion/data/repositories/cotizacion_repository_impl.dart';
import '../../features/cotizacion/domain/repositories/cotizacion_repository.dart';
import '../../features/cotizacion/presentation/controllers/cotizacion_controller.dart';

final sl = GetIt.instance;

AppDatabase get appDatabaseProvider => sl<AppDatabase>();

Future<void> init() async {
  final database = AppDatabase();

  // =========================
  // DATABASE
  // =========================
  sl.registerSingleton<AppDatabase>(
    database,
  );

  // =========================
  // NETWORK
  // =========================
  sl.registerLazySingleton<Dio>(
    () => DioClient.createDio(),
  );

  // =========================
  // FIREBASE
  // =========================
  sl.registerSingleton<FirebaseAuth>(
    FirebaseAuth.instance,
  );

  sl.registerSingleton<FirebaseFirestore>(
    FirebaseFirestore.instance,
  );

  sl.registerSingleton<GoogleSignIn>(
    GoogleSignIn(),
  );

  sl.registerLazySingleton<ImagePicker>(
    () => ImagePicker(),
  );

  sl.registerLazySingleton<LocalAuthentication>(
    () => LocalAuthentication(),
  );

  // =========================
  // SYNC
  // =========================
  sl.registerLazySingleton<SyncService>(
    () => SyncService(
      firestore: sl<FirebaseFirestore>(),
      database: sl<AppDatabase>(),
    ),
  );

  // =========================
  // AUTH
  // =========================
  sl.registerLazySingleton<FirebaseAuthDataSource>(
    () => FirebaseAuthDataSourceImpl(
      sl<FirebaseAuth>(),
      sl<GoogleSignIn>(),
    ),
  );

  sl.registerLazySingleton<FirebaseAuthRepository>(
    () => FirebaseAuthRepositoryImpl(
      sl<FirebaseAuthDataSource>(),
    ),
  );

  sl.registerFactory<SignInWithGoogleUseCase>(
    () => SignInWithGoogleUseCase(
      repository: sl<FirebaseAuthRepository>(),
    ),
  );

  sl.registerFactory<SignInWithAppleUseCase>(
    () => SignInWithAppleUseCase(
      repository: sl<FirebaseAuthRepository>(),
    ),
  );

  sl.registerFactory<SignOutUseCase>(
    () => SignOutUseCase(
      repository: sl<FirebaseAuthRepository>(),
    ),
  );

  sl.registerLazySingleton<BiometricDataSource>(
    () => BiometricDataSourceImpl(
      auth: sl<LocalAuthentication>(),
    ),
  );

  sl.registerFactory<AuthenticateBiometricUseCase>(
    () => AuthenticateBiometricUseCase(
      dataSource: sl<BiometricDataSource>(),
    ),
  );

  // =========================
  // PRODUCTS
  // =========================
  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(
      database: sl<AppDatabase>(),
    ),
  );

  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      localDataSource: sl<ProductLocalDataSource>(),
      syncService: sl<SyncService>(),
    ),
  );

  sl.registerFactory<GetProductsUseCase>(
    () => GetProductsUseCase(
      repository: sl<ProductRepository>(),
    ),
  );

  sl.registerFactory<GetProductDetailUseCase>(
    () => GetProductDetailUseCase(
      repository: sl<ProductRepository>(),
    ),
  );

  sl.registerFactory<SearchProductsUseCase>(
    () => SearchProductsUseCase(
      repository: sl<ProductRepository>(),
    ),
  );

  sl.registerFactory<UpdateProductPhotoUseCase>(
    () => UpdateProductPhotoUseCase(
      repository: sl<ProductRepository>(),
    ),
  );

  // =========================
  // ARTISANS
  // =========================
  sl.registerLazySingleton<ArtisanRemoteDataSource>(
    () => ArtisanRemoteDataSourceImpl(
      client: sl<Dio>(),
    ),
  );

  sl.registerLazySingleton<ArtisanPhotoLocalDataSource>(
    () => const ArtisanPhotoLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<ArtisanRepository>(
    () => ArtisanRepositoryImpl(
      remoteDataSource: sl<ArtisanRemoteDataSource>(),
    ),
  );

  sl.registerFactory<GetArtisansUseCase>(
    () => GetArtisansUseCase(
      repository: sl<ArtisanRepository>(),
    ),
  );

  // =========================
  // FAVORITES
  // =========================
  sl.registerLazySingleton<FavoriteLocalDataSource>(
    () => FavoriteLocalDataSourceImpl(
      database: sl<AppDatabase>(),
    ),
  );

  sl.registerLazySingleton<FavoriteRepository>(
    () => FavoriteRepositoryImpl(
      localDataSource: sl<FavoriteLocalDataSource>(),
      syncService: sl<SyncService>(),
    ),
  );

  sl.registerFactory<GetFavoritesUseCase>(
    () => GetFavoritesUseCase(
      repository: sl<FavoriteRepository>(),
    ),
  );

  sl.registerFactory<AddFavoriteUseCase>(
    () => AddFavoriteUseCase(
      repository: sl<FavoriteRepository>(),
    ),
  );

  sl.registerFactory<RemoveFavoriteUseCase>(
    () => RemoveFavoriteUseCase(
      repository: sl<FavoriteRepository>(),
    ),
  );

  // =========================
  // CAMERA
  // =========================
  sl.registerLazySingleton<CameraDataSource>(
    () => CameraDataSourceImpl(
      picker: sl<ImagePicker>(),
      permissionService: sl<PermissionService>(),
    ),
  );

  sl.registerLazySingleton<CameraRepository>(
    () => CameraRepositoryImpl(
      dataSource: sl<CameraDataSource>(),
    ),
  );

  sl.registerFactory<TakePhotoUseCase>(
    () => TakePhotoUseCase(
      repository: sl<CameraRepository>(),
    ),
  );

  sl.registerFactory<PickFromGalleryUseCase>(
    () => PickFromGalleryUseCase(
      repository: sl<CameraRepository>(),
    ),
  );

  // =========================
  // LOCATION
  // =========================
  sl.registerLazySingleton<PermissionService>(
    () => const PermissionServiceImpl(),
  );

  sl.registerLazySingleton<LocationDataSource>(
    () => LocationDataSourceImpl(
      permissionService: sl<PermissionService>(),
    ),
  );

  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(
      dataSource: sl<LocationDataSource>(),
    ),
  );

  sl.registerLazySingleton<LocationRepositoryImpl>(
    () => sl<LocationRepository>() as LocationRepositoryImpl,
  );

  sl.registerFactory<GetCurrentLocationUseCase>(
    () => GetCurrentLocationUseCase(
      repository: sl<LocationRepository>(),
    ),
  );

  sl.registerFactory<WatchLocationUseCase>(
    () => WatchLocationUseCase(
      repository: sl<LocationRepository>(),
    ),
  );

  // =========================
  // AI CHAT
  // =========================
  sl.registerLazySingleton<GeminiDataSource>(
    () => GeminiDataSourceImpl(
      auth: sl<FirebaseAuth>(),
    ),
  );

  sl.registerLazySingleton<AiChatRepository>(
    () => AiChatRepositoryImpl(
      gemini: sl<GeminiDataSource>(),
      firestore: sl<FirebaseFirestore>(),
    ),
  );

  sl.registerFactory<SendMessageStreamingUseCase>(
    () => SendMessageStreamingUseCase(
      sl<AiChatRepository>(),
    ),
  );

  sl.registerFactory<SendMessageUseCase>(
    () => SendMessageUseCase(
      sl<AiChatRepository>(),
    ),
  );

  sl.registerFactory<GetChatHistoryUseCase>(
    () => GetChatHistoryUseCase(
      sl<AiChatRepository>(),
    ),
  );

  sl.registerFactory<SaveChatMessageUseCase>(
    () => SaveChatMessageUseCase(
      sl<AiChatRepository>(),
    ),
  );

  // =========================
  // VISION ANALYSIS
  // =========================
  sl.registerLazySingleton<VisionDataSource>(
    () => VisionDataSourceImpl(
      auth: sl<FirebaseAuth>(),
    ),
  );

  sl.registerLazySingleton<ImageAnalysisRepository>(
    () => ImageAnalysisRepositoryImpl(
      vision: sl<VisionDataSource>(),
      firestore: sl<FirebaseFirestore>(),
    ),
  );

  sl.registerFactory<AnalyzeImageUseCase>(
    () => AnalyzeImageUseCase(
      sl<ImageAnalysisRepository>(),
    ),
  );

  sl.registerFactory<AskAboutImageUseCase>(
    () => AskAboutImageUseCase(
      sl<ImageAnalysisRepository>(),
    ),
  );

  // =========================
  // COTIZACION
  // =========================
  sl.registerLazySingleton<CotizacionDataSource>(
    () => CotizacionFirestoreDataSource(
      firestore: sl<FirebaseFirestore>(),
    ),
  );

  sl.registerLazySingleton<CotizacionRepository>(
    () => CotizacionRepositoryImpl(
      dataSource: sl<CotizacionDataSource>(),
    ),
  );

  sl.registerFactory<CotizacionNotifier>(
    () => CotizacionNotifier(
      authenticate: sl<AuthenticateBiometricUseCase>(),
      analyzeImage: sl<AnalyzeImageUseCase>(),
      getLocation: sl<GetCurrentLocationUseCase>(),
      sendMessage: sl<SendMessageStreamingUseCase>(),
      takePhoto: sl<TakePhotoUseCase>(),
      pickGallery: sl<PickFromGalleryUseCase>(),
      repository: sl<CotizacionRepository>(),
    ),
  );
}
