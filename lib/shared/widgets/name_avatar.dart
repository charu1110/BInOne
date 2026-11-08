import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A coloured circle with a person's initials, e.g. "AV" for Asha Verma.
class NameAvatar extends StatelessWidget {
  const NameAvatar({super.key, required this.name, this.radius = 22});

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context, avatarColor(name));
    return CircleAvatar(
      radius: radius,
      backgroundColor: tone.container,
      child: Text(
        initialsOf(name),
        style: TextStyle(
          color: tone.onContainer,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.75,
        ),
      ),
    );
  }
}

/// First letters of the first and last word: "Asha Rani Verma" → "AV".
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  final first = words.first.characters.first;
  final last = words.length > 1 ? words.last.characters.first : '';
  return (first + last).toUpperCase();
}

/// The same name always gets the same colour.
Color avatarColor(String name) {
  final sum = name.codeUnits.fold(0, (a, b) => a + b);
  return AppColors.avatars[sum % AppColors.avatars.length];
}
