import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/config/app_lock_config.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import 'app_lock_settings.dart';
import 'device_unlocker.dart';
import '../../core/theme/app_icons.dart';

/// Covers the whole app with a lock screen when app lock is on: when the app
/// starts, and when it comes back after [appLockAfter] in the background.
/// Only for a signed-in agent — the login screen needs no lock.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  /// Locked until the first unlock after the app starts.
  bool _locked = true;
  bool _unlocking = false;
  DateTime? _backgroundSince;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        _backgroundSince ??= DateTime.now();
      case AppLifecycleState.resumed:
        final since = _backgroundSince;
        _backgroundSince = null;
        if (since != null &&
            DateTime.now().difference(since) >= appLockAfter &&
            !_unlocking) {
          setState(() => _locked = true);
        }
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_unlocking) return;
    setState(() => _unlocking = true);
    final ok = await ref
        .read(deviceUnlockerProvider)
        .unlock(AppLocalizations.of(context).lockReason);
    if (!mounted) return;
    setState(() {
      _unlocking = false;
      if (ok) _locked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Turned on just now (it was loaded as off): the agent has just unlocked
    // to switch it on, so don't lock until next time.
    ref.listen(appLockEnabledProvider, (previous, next) {
      if (previous?.value == false && next.value == true) _locked = false;
    });
    final enabled = ref.watch(appLockEnabledProvider).value ?? false;
    final session = ref.watch(sessionProvider).value;
    final signedIn = session != null && !session.isAnonymous;
    final showLock = enabled && signedIn && _locked;
    // The app stays underneath (open screens and half-typed forms are kept);
    // the lock screen just covers it.
    return Stack(
      children: [
        ExcludeSemantics(excluding: showLock, child: widget.child),
        if (showLock)
          Positioned.fill(
            child: _LockScreen(busy: _unlocking, onUnlock: _unlock),
          ),
      ],
    );
  }
}

class _LockScreen extends StatefulWidget {
  const _LockScreen({required this.busy, required this.onUnlock});

  final bool busy;
  final VoidCallback onUnlock;

  @override
  State<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<_LockScreen> {
  @override
  void initState() {
    super.initState();
    // Ask straight away, so unlocking is one touch of the finger.
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onUnlock());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = Tone.of(context, AppColors.brand);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: tone.container,
                  child: Icon(
                    AppIcons.lockOutline,
                    size: 40,
                    color: tone.onContainer,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.lockTitle,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(l10n.lockHelp, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: widget.busy ? null : widget.onUnlock,
                  icon: const Icon(AppIcons.fingerprint),
                  label: Text(l10n.lockUnlock),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
