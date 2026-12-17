/// Sizes that shape the whole app's look, in one place so they can be tuned
/// without touching any screen.
abstract final class AppSizes {
  /// Every text in the app is multiplied by this, on top of the phone's own
  /// font-size setting. 1.0 = Flutter's default; lower = smaller text.
  static const textScale = 0.9;

  /// The largest the phone's font setting may push text, so very large
  /// settings don't break layouts. 1.0 = no growth beyond [textScale].
  static const maxPhoneTextScale = 1.3;

  /// Corner rounding.
  static const cardRadius = 16.0;
  static const inputRadius = 12.0;
  static const chipRadius = 20.0;

  /// Bottom corners of the blue top bars (Home's header uses a bit more).
  static const barRadius = 18.0;

  /// How long list rows take to fade in when a screen opens (gentle, not
  /// playful), and the extra delay for each following row.
  static const fadeInDuration = Duration(milliseconds: 320);
  static const fadeInStagger = Duration(milliseconds: 50);

  /// How strongly list cards are washed with their own colour (0 = white).
  static const listTint = 0.07;

  /// Height of the main buttons (Save, Mark paid, …). 44+ stays easy to tap.
  static const buttonHeight = 44.0;
}
