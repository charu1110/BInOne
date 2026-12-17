import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_icons.dart';

final _typedFormat = DateFormat('dd-MM-yyyy');

/// A date typed as DD-MM-YYYY (dashes are added automatically), with a
/// calendar button as an alternative. Typing is faster for far-away dates
/// like birthdays than scrolling a calendar back decades.
class DateFormField extends StatelessWidget {
  const DateFormField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.pickerTooltip,
    required this.firstDate,
    required this.lastDate,
    this.validator,
    this.helperText,
  });

  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final String pickerTooltip;
  final DateTime firstDate;
  final DateTime lastDate;
  final FormFieldValidator<String>? validator;

  /// Explanation shown under the field, e.g. what the date means.
  final String? helperText;

  Future<void> _pick(BuildContext context) async {
    DateTime? current;
    try {
      current = _typedFormat.parseStrict(controller.text);
    } on FormatException {
      current = null;
    }
    final inRange =
        current != null &&
        !current.isBefore(firstDate) &&
        !current.isAfter(lastDate);

    final picked = await showDatePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDate: inRange ? current : lastDate,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) controller.text = _typedFormat.format(picked);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [_DateDashesFormatter()],
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        helperMaxLines: 4,
        suffixIcon: IconButton(
          tooltip: pickerTooltip,
          icon: const Icon(AppIcons.calendarMonthOutlined),
          onPressed: () => _pick(context),
        ),
      ),
      validator: validator,
    );
  }
}

/// Keeps up to 8 digits and shows them as DD-MM-YYYY while typing.
class _DateDashesFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final capped = digits.length > 8 ? digits.substring(0, 8) : digits;
    final text = StringBuffer();
    for (var i = 0; i < capped.length; i++) {
      if (i == 2 || i == 4) text.write('-');
      text.write(capped[i]);
    }
    return TextEditingValue(
      text: text.toString(),
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
