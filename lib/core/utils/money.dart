final _amountPattern = RegExp(r'^(\d{1,12})(?:\.(\d{1,2}))?$');

/// Reads a rupee amount typed by the agent ("25000", "4,962.7", "₹ 1,200.50")
/// as whole paise, without floating point. Returns null if it isn't a valid
/// amount with at most 2 decimals.
int? parseRupeesToPaise(String input) {
  final cleaned = input.replaceAll(RegExp(r'[₹,\s]'), '');
  final match = _amountPattern.firstMatch(cleaned);
  if (match == null) return null;
  final rupees = int.parse(match.group(1)!);
  final paise = int.parse((match.group(2) ?? '').padRight(2, '0'));
  return rupees * 100 + paise;
}

/// Paise back to what the agent would type: "25000" or "4962.70".
String paiseToInput(int paise) {
  final rupees = paise ~/ 100;
  final remainder = paise % 100;
  return remainder == 0
      ? '$rupees'
      : '$rupees.${remainder.toString().padLeft(2, '0')}';
}
