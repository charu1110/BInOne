import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether the app asks for the fingerprint / phone PIN. Kept on this phone
/// only: it's about this device, not the agent's data.
class AppLockSetting extends AsyncNotifier<bool> {
  static const _key = 'appLockEnabled';

  @override
  Future<bool> build() async =>
      (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  Future<void> set(bool enabled) async {
    await (await SharedPreferences.getInstance()).setBool(_key, enabled);
    state = AsyncData(enabled);
  }
}

final appLockEnabledProvider = AsyncNotifierProvider<AppLockSetting, bool>(
  AppLockSetting.new,
);
