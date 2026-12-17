import 'package:flutter/material.dart';

/// Every colour the app uses, by meaning. Screens pick a colour by what it
/// says (e.g. [danger] for "lapsed"), never by hex value, so the look can be
/// tuned here in one place.
abstract final class AppColors {
  /// Seed for the whole Material 3 colour scheme, and the Home header
  /// ("Fresh blue", chosen by the owner 2026-11-14).
  static const brand = Color(0xFF1E5FB4);

  /// The "In grace" number on Home, as in the agreed demo.
  static const graceAmber = Color(0xFFD97706);

  /// Light-mode page background: a soft blue-grey, so white cards stand out.
  static const pageLight = Color(0xFFF4F7FC);

  // Status
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFD32F2F);
  static const info = Color(0xFF1565C0);
  static const neutral = Color(0xFF607D8B);

  // Policy types
  static const life = Color(0xFF3F51B5);
  static const health = Color(0xFF00897B);
  static const motor = Color(0xFFEF6C00);
  static const otherType = Color(0xFF8D6E63);

  // Sections and actions
  static const family = Color(0xFF8E24AA);
  static const money = Color(0xFF00838F);
  static const people = Color(0xFF5C6BC0);
  static const whatsapp = Color(0xFF25D366);
  static const gold = Color(0xFFC79100);

  /// Avatars pick one of these from the person's name, so the same client
  /// always gets the same colour and neighbours in a list look different.
  static const avatars = [people, life, health, motor, family, money, info];
}

/// A colour with matching light background and text for cards and badges,
/// worked out for the current light/dark theme.
class Tone {
  const Tone({
    required this.color,
    required this.container,
    required this.onContainer,
  });

  final Color color;
  final Color container;
  final Color onContainer;

  static final _cache = <(Color, Brightness), Tone>{};

  factory Tone.of(BuildContext context, Color seed) {
    final brightness = Theme.of(context).brightness;
    return _cache.putIfAbsent((seed, brightness), () {
      final scheme = ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
      );
      return Tone(
        color: scheme.primary,
        container: scheme.primaryContainer,
        onContainer: scheme.onPrimaryContainer,
      );
    });
  }
}
