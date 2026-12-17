import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_sizes.dart';
import 'core/theme/app_theme.dart';
import 'features/lock/app_lock_gate.dart';
import 'l10n/app_localizations.dart';

class BinOneApp extends ConsumerWidget {
  const BinOneApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      // No "DEBUG" ribbon, even in builds run from the laptop (demos).
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // Always the light "fresh blue" look, even when the phone is in dark
      // mode (owner, 2026-11-14). The dark theme stays for a later setting.
      themeMode: ThemeMode.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) =>
          _AppTextScale(child: AppLockGate(child: child!)),
    );
  }
}

/// Applies [AppSizes.textScale] to every text in the app, while still
/// following (up to a limit) the font size chosen in the phone's settings.
class _AppTextScale extends StatelessWidget {
  const _AppTextScale({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final phoneScale = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: AppSizes.maxPhoneTextScale)
        .scale(1);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(phoneScale * AppSizes.textScale),
      ),
      child: child,
    );
  }
}
