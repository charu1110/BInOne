/// Opens the phone's dialer with [mobile] filled in (nothing is dialled
/// until the user taps call).
Uri callUri(String mobile) => Uri(scheme: 'tel', path: mobile);

/// Opens a WhatsApp chat with [mobile]. wa.me wants digits only, with the
/// country code and no "+".
Uri whatsAppUri(String mobile) =>
    Uri.https('wa.me', '/${mobile.replaceAll(RegExp(r'\D'), '')}');
