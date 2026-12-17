import 'package:binone/features/lock/device_unlocker.dart';

/// Stand-in for the fingerprint / phone PIN prompt.
class FakeUnlocker implements DeviceUnlocker {
  bool available = true;

  /// What the next prompt answers.
  bool passes = true;
  int prompts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> unlock(String reason) async {
    prompts++;
    return passes;
  }
}
