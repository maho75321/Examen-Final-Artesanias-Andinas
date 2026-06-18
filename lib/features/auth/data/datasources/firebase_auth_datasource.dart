// =============================================================================
//  lib/features/auth/data/datasources/firebase_auth_datasource.dart
//
//  LAB 15 — DATASOURCE DE FIREBASE AUTH: GOOGLE + APPLE SIGN-IN
//  ─────────────────────────────────────────────────────────────────────────
//  Implementa el contrato AuthRemoteDataSource del Lab 09/10, pero ahora
//  usando Firebase Auth en lugar de FakeStore API.
//
//  REEMPLAZA: AuthRemoteDataSourceImpl (FakeStore API del Lab 09)
//  MANTIENE:  El mismo contrato de la capa Domain (AuthRepository)
//             → la capa Domain NO sabe que cambiamos la fuente de datos
//
//  FLUJO GOOGLE SIGN-IN (OAuth 2.0 + PKCE):
//    1. GoogleSignIn.signIn() → pantalla nativa de selección de cuenta
//    2. googleUser.authentication → accessToken + idToken (JWT de Google)
//    3. GoogleAuthProvider.credential() → credencial para Firebase
//    4. FirebaseAuth.signInWithCredential() → UID Firebase + JWT Firebase
//    5. authStateChanges() Stream emite User? → UI reactiva
//
//  FLUJO APPLE SIGN-IN (requiere nonce SHA-256 contra replay attacks):
//    1. _generateNonce() → rawNonce aleatorio
//    2. _sha256(rawNonce) → nonce hasheado
//    3. SignInWithApple.getAppleIDCredential(nonce: hashedNonce)
//    4. OAuthProvider('apple.com').credential(rawNonce: rawNonce)
//    5. FirebaseAuth.signInWithCredential() → UID Firebase + JWT Firebase
// =============================================================================

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../core/errors/exceptions.dart';

abstract class FirebaseAuthDataSource {
  Future<UserCredential?> signInWithGoogle();
  Future<UserCredential?> signInWithApple();
  Future<void>            signOut();
  Stream<User?>           get authStateChanges;
  User?                   get currentUser;
  Future<void>            reloadUser();
}

class FirebaseAuthDataSourceImpl implements FirebaseAuthDataSource {
  final FirebaseAuth  _auth;
  final GoogleSignIn  _googleSignIn;

  const FirebaseAuthDataSourceImpl(this._auth, this._googleSignIn);

  // ═══════════════════════════════════════════════════════════════════════
  //  GOOGLE SIGN-IN
  // ═══════════════════════════════════════════════════════════════════════

  @override
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // 1. Abrir selector de cuenta Google (UI nativa del SO)
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // usuario canceló

      // 2. Obtener tokens OAuth de Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // 3. Crear credencial Firebase con el ID Token de Google
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken:     googleAuth.idToken,   // JWT firmado por Google
      );

      // 4. Firebase verifica el JWT con Google y emite su propio JWT
      return await _auth.signInWithCredential(credential);
      // → authStateChanges() emite User? automáticamente
    } on FirebaseAuthException catch (e) {
      throw ServerException(
        message: _mapFirebaseError(e.code),
        statusCode: null,
      );
    } catch (e) {
      throw ServerException(message: 'Error en Google Sign-In: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  //  APPLE SIGN-IN (con nonce criptográfico — obligatorio en iOS)
  // ═══════════════════════════════════════════════════════════════════════

  @override
  Future<UserCredential?> signInWithApple() async {
    try {
      // 1. Generar nonce aleatorio (previene replay attacks)
      final rawNonce = _generateNonce();
      // 2. Hash SHA-256 del nonce (Apple firma este hash en el ID Token)
      final hashedNonce = _sha256ofString(rawNonce);

      // 3. Solicitar autenticación a Apple con el nonce
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce, // Apple incluye este hash en el JWT
      );

      // 4. Crear credencial OAuth para Firebase
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken:  appleCredential.identityToken, // JWT de Apple
        rawNonce: rawNonce, // Firebase verifica SHA256(rawNonce)==hashedNonce
      );

      // 5. Firebase verifica el JWT de Apple y registra/actualiza el usuario
      final userCredential =
          await _auth.signInWithCredential(oauthCredential);

      // 6. Guardar nombre (Apple SOLO lo provee la PRIMERA vez)
      final givenName  = appleCredential.givenName;
      final familyName = appleCredential.familyName;
      if (givenName != null || familyName != null) {
        final displayName = [givenName, familyName]
            .where((n) => n != null)
            .join(' ');
        if (displayName.isNotEmpty) {
          await userCredential.user?.updateDisplayName(displayName);
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw ServerException(message: _mapFirebaseError(e.code));
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      throw ServerException(message: 'Error en Apple Sign-In: ${e.message}');
    } catch (e) {
      throw ServerException(message: 'Error en Apple Sign-In: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  //  CIERRE DE SESIÓN
  // ═══════════════════════════════════════════════════════════════════════

  @override
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(), // revocar token de Google también
    ]);
    // authStateChanges() emite null automáticamente → UI reactiva
  }

  // ═══════════════════════════════════════════════════════════════════════
  //  GETTERS REACTIVOS
  // ═══════════════════════════════════════════════════════════════════════

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<void> reloadUser() => _auth.currentUser?.reload() ?? Future.value();

  // ═══════════════════════════════════════════════════════════════════════
  //  HELPERS PRIVADOS
  // ═══════════════════════════════════════════════════════════════════════

  /// Genera un nonce aleatorio de 32 caracteres.
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
        length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  /// Hash SHA-256 del nonce para enviarlo a Apple.
  String _sha256ofString(String input) {
    final bytes  = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Mapea códigos de error de Firebase a mensajes legibles en español.
  String _mapFirebaseError(String code) => switch (code) {
    'account-exists-with-different-credential' =>
        'Ya existe una cuenta con este email usando otro proveedor',
    'invalid-credential'      => 'Credenciales inválidas o expiradas',
    'user-disabled'           => 'Esta cuenta ha sido deshabilitada',
    'user-not-found'          => 'No existe una cuenta con este email',
    'network-request-failed'  => 'Sin conexión a internet',
    'too-many-requests'       => 'Demasiados intentos. Espera un momento',
    'operation-not-allowed'   => 'Método de autenticación no habilitado',
    'popup-closed-by-user'    => 'Inicio de sesión cancelado',
    _                         => 'Error de autenticación: $code',
  };
}
