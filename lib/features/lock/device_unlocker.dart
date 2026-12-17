import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// The phone's own lock — fingerprint, face, or the phone's PIN / pattern.
/// BInOne never stores a password of its own. Separate from the plugin so
/// tests can fake it.
abstract class DeviceUnlocker {
  /// Whether the phone has a screen lock or fingerprint set up at all.
  Future<bool> isAvailable();

  /// Shows the phone's unlock prompt; true when the agent passed it.
  Future<bool> unlock(String reason);
}

class LocalAuthUnlocker implements DeviceUnlocker {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() => _auth.isDeviceSupported();

  @override
  Future<bool> unlock(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        // Fingerprint or the phone's PIN / pattern, whichever the agent uses.
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      // Cancelled, too many tries, no lock set up: stay locked.
      return false;
    }
  }
}

final deviceUnlockerProvider = Provider<DeviceUnlocker>(
  (ref) => LocalAuthUnlocker(),
);
