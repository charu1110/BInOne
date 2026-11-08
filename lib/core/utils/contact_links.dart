/// Opens the phone's dialer with [mobile] filled in (nothing is dialled
/// until the user taps call).
Uri callUri(String mobile) => Uri(scheme: 'tel', path: mobile);

/// Opens a WhatsApp chat with [mobile], with [message] typed in and ready to
/// send. wa.me wants digits only, with the country code and no "+".
Uri whatsAppUri(String mobile, {String? message}) => Uri.https(
  'wa.me',
  '/${mobile.replaceAll(RegExp(r'\D'), '')}',
  message == null ? null : {'text': message},
);
