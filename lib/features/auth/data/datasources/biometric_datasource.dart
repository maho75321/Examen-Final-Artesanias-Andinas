import 'package:flutter/services.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

abstract class BiometricDataSource {
  Future<bool> isBiometricAvailable();

  Future<List<BiometricType>> getAvailableBiometrics();

  Future<bool> authenticate({required String reason});
}

class BiometricDataSourceImpl implements BiometricDataSource {
  final LocalAuthentication auth;

  const BiometricDataSourceImpl({required this.auth});

  @override
  Future<bool> isBiometricAvailable() async {
    final canCheck = await auth.canCheckBiometrics;
    final isSupported = await auth.isDeviceSupported();
    return canCheck && isSupported;
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() {
    return auth.getAvailableBiometrics();
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      return await auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } on PlatformException catch (e) {
      if (e.code == auth_error.notAvailable ||
          e.code == auth_error.notEnrolled) {
        return false;
      }

      if (e.code == auth_error.lockedOut ||
          e.code == auth_error.permanentlyLockedOut) {
        throw Exception('Biometria bloqueada. Usa tu PIN.');
      }

      rethrow;
    }
  }
}
