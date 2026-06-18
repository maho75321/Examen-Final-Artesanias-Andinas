import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/firebase_providers.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/products/presentation/pages/product_list_page.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/artisans/presentation/pages/artisan_list_page.dart';
import '../../features/camera/presentation/pages/camera_page.dart';
import '../../features/location/presentation/pages/location_page.dart';
import '../../features/ai_chat/presentation/pages/chat_page.dart';
import '../../features/vision_analysis/presentation/pages/vision_analysis_page.dart';
import '../../features/cotizacion/presentation/pages/cotizacion_page.dart';

final appRouterProvider =
    Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final isAuth = authState.valueOrNull != null;
  final isUnlocked = ref.watch(sessionUnlockedProvider);

  return GoRouter(
    initialLocation: '/login',

    redirect: (context, state) {
      final login =
          state.matchedLocation ==
              '/login';

      if (authState.isLoading) {
        return null;
      }

      if (!isAuth && !login) {
        return '/login';
      }

      if (isAuth && !isUnlocked && !login) {
        return '/login';
      }

      if (isAuth && isUnlocked && login) {
        return '/products';
      }

      return null;
    },

    routes: [

      // HOME
      GoRoute(
        path: '/',
        builder: (_, __) =>
            const LoginPage(),
      ),

      // LOGIN
      GoRoute(
        path: '/login',
        builder: (_, __) =>
            const LoginPage(),
      ),

      // PRODUCTS
      GoRoute(
        path: '/products',
        builder: (_, __) =>
            const ProductListPage(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) {
              final id =
                  int.tryParse(
                        state.pathParameters[
                                'id'] ??
                            '0',
                      ) ??
                      0;

              return ProductDetailPage(
                productId: id,
              );
            },
          ),
        ],
      ),

      // ARTISANS
      GoRoute(
        path: '/artisans',
        builder: (_, __) =>
            const ArtisanListPage(),
      ),

      // FAVORITES
      GoRoute(
        path: '/favorites',
        builder: (_, __) =>
            const FavoritesPage(),
      ),

      // LOCATION
      GoRoute(
        path: '/location',
        name: 'location',
        builder: (_, __) =>
            const LocationPage(),
      ),

      // CAMERA
      GoRoute(
        path: '/camera',
        name: 'camera',
        builder: (_, state) {
          final source = state.uri.queryParameters['source'];
          final initialAction = source == 'camera'
              ? CameraInitialAction.takePhoto
              : source == 'gallery'
                  ? CameraInitialAction.pickGallery
                  : CameraInitialAction.none;

          return CameraPage(initialAction: initialAction);
        },
      ),

      // AI CHAT
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (_, state) {
          final extra = state.extra as Map<String, String?>?;

          return ChatPage(
            productContext: extra?['productContext'],
            productName: extra?['productName'],
          );
        },
      ),

      // VISION ANALYSIS
      GoRoute(
        path: '/vision',
        name: 'vision',
        builder: (_, state) {
          final extra = state.extra as Map<String, String?>;

          return VisionAnalysisPage(
            imagePath: extra['imagePath']!,
            productContext: extra['productContext'],
          );
        },
      ),

      // COTIZACION
      GoRoute(
        path: '/cotizacion',
        name: 'cotizacion',
        builder: (_, __) => const CotizacionPage(),
      ),
    ],
  );
});

final appRouter = appRouterProvider;
