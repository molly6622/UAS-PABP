// lib/services/biometric_service.dart
// Platform-specific feature: Biometric Auth (fingerprint / face)
import 'package:local_auth/local_auth.dart';

class BiometricService {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Apakah perangkat mendukung biometrik?
  static Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      return canCheck && isDeviceSupported;
    } catch (_) {
      return false;
    }
  }

  /// Tampilkan dialog biometrik dan kembalikan true jika berhasil
  static Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Gunakan sidik jari atau Face ID untuk masuk ke KampusLapor',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // fallback ke PIN kalau biometrik gagal
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
