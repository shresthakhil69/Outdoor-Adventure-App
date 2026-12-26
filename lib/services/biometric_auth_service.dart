import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricAuthResult {
  success,
  failed,
  notEnrolled,
  notAvailable,
  lockedOut,
  cancelled,
}

class BiometricAuthService {
  static final BiometricAuthService instance = BiometricAuthService();
  final LocalAuthentication _auth = LocalAuthentication();

  /// Check if the device supports biometric authentication and if biometrics are enrolled.
  Future<bool> canAuthenticate() async {
    try {
      final bool canCheckBiometrics = await _auth.canCheckBiometrics;
      final bool isSupported = await _auth.isDeviceSupported();
      return canCheckBiometrics || isSupported;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Get list of available biometric types (fingerprint, face, etc.)
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException catch (_) {
      return [];
    }
  }

  /// Prompt the user to authenticate using biometrics with detailed result handling.
  Future<BiometricAuthResult> authenticateWithDetails({
    String reason = 'Please authenticate to access Outdoor Adventure',
  }) async {
    try {
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
      return didAuthenticate ? BiometricAuthResult.success : BiometricAuthResult.cancelled;
    } on PlatformException catch (e) {
      switch (e.code) {
        case 'NotAvailable':
        case 'HardwareNotAvailable':
        case 'NoHardware':
          return BiometricAuthResult.notAvailable;
        case 'NotEnrolled':
          return BiometricAuthResult.notEnrolled;
        case 'LockedOut':
        case 'PermanentlyLockedOut':
          return BiometricAuthResult.lockedOut;
        default:
          return BiometricAuthResult.failed;
      }
    }
  }

  /// Backward-compatible simple authenticate method
  Future<bool> authenticate({
    String reason = 'Please authenticate to access Outdoor Adventure',
  }) async {
    final result = await authenticateWithDetails(reason: reason);
    return result == BiometricAuthResult.success;
  }
}
