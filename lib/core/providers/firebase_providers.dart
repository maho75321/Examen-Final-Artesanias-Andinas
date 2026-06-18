// =============================================================================
//  lib/core/providers/firebase_providers.dart
//
//  LAB 15 — PROVIDERS DE FIREBASE AUTH CON RIVERPOD
//  ─────────────────────────────────────────────────────────────────────────
//  CONCEPTO CLAVE: Firebase mantiene la sesión automáticamente usando
//  authStateChanges() — un Stream que emite User al iniciar sesión y null
//  al cerrarla. Esto REEMPLAZA el SecureStorageService del Lab 12 para
//  la gestión del token JWT (Firebase lo administra internamente).
//
//  DIFERENCIA Lab 12 vs Lab 15:
//  Lab 12: token → flutter_secure_storage (manual)
//  Lab 15: token → Firebase SDK interno (Keychain/Keystore gestionado
//          automáticamente, renovación automática cada 1 hora)
//
//  GRAFO DE PROVIDERS:
//    FirebaseAuth.instance
//        └── firebaseAuthProvider (Provider<FirebaseAuth>)
//                └── authStateProvider (StreamProvider<User?>)
//                        ├── isAuthenticatedProvider (Provider<bool>)
//                        └── currentFirebaseUserProvider (Provider<User?>)
// =============================================================================

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ── Instancias singleton de Firebase ─────────────────────────────────────

/// Singleton de FirebaseAuth accesible desde cualquier provider o widget.
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

/// Singleton de GoogleSignIn con los scopes necesarios.
final googleSignInProvider = Provider<GoogleSignIn>(
  (ref) => GoogleSignIn(
    scopes: ['email', 'profile'],
  ),
);

/// Singleton de Firestore para la sincronización Cloud→Local (Lab 16).
final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

// ── Stream reactivo del estado de autenticación ───────────────────────────

/// ⭐ PROVIDER CENTRAL del Lab 15.
///
/// authStateChanges() emite automáticamente:
///   • User?  != null → usuario autenticado
///   • User?  == null → sesión cerrada o no iniciada
///
/// StreamProvider<T>: Riverpod convierte el Stream en AsyncValue<User?>.
/// La UI que haga ref.watch(authStateProvider) reconstruye automáticamente
/// cuando cambia el estado de sesión — sin ningún código adicional.
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
  // Firebase SDK persiste el token en Keychain (iOS) / Keystore (Android)
  // El Stream emite el último estado al abrir la app → sesión restaurada
);

// ── Providers derivados ───────────────────────────────────────────────────

/// true si hay sesión activa válida. Usado en GoRouter para redirigir.
final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authStateProvider).valueOrNull != null,
);

final sessionUnlockedProvider = StateProvider<bool>((ref) => false);

/// Usuario de Firebase actual. null si no autenticado.
final currentFirebaseUserProvider = Provider<User?>(
  (ref) => ref.watch(authStateProvider).valueOrNull,
);

/// UID del usuario actual. Empty string si no autenticado.
final currentUserIdProvider = Provider<String>(
  (ref) => ref.watch(currentFirebaseUserProvider)?.uid ?? '',
);

/// Email del usuario actual. null si no autenticado.
final currentUserEmailProvider = Provider<String?>(
  (ref) => ref.watch(currentFirebaseUserProvider)?.email,
);

/// Nombre visible del usuario (Google/Apple display name).
final currentUserDisplayNameProvider = Provider<String>(
  (ref) {
    final user = ref.watch(currentFirebaseUserProvider);
    return user?.displayName ?? user?.email?.split('@').first ?? 'Usuario';
  },
);

/// Foto de perfil del usuario (URL de Google/Apple).
final currentUserPhotoUrlProvider = Provider<String?>(
  (ref) => ref.watch(currentFirebaseUserProvider)?.photoURL,
);
