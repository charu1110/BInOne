// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BInOne';

  @override
  String get navHome => 'Home';

  @override
  String get navClients => 'Clients';

  @override
  String get navPolicies => 'Policies';

  @override
  String get navDues => 'Dues';

  @override
  String get navMore => 'More';

  @override
  String get dashboardEmptyTitle => 'Welcome to BInOne';

  @override
  String get dashboardEmptyMessage =>
      'Your dues, renewals and commissions will appear here once you add clients and policies.';

  @override
  String get clientsEmptyTitle => 'No clients yet';

  @override
  String get clientsEmptyMessage =>
      'Clients and their families will appear here.';

  @override
  String get policiesEmptyTitle => 'No policies yet';

  @override
  String get policiesEmptyMessage =>
      'Policies from every insurance company will appear here in one list.';

  @override
  String get duesEmptyTitle => 'Nothing due';

  @override
  String get duesEmptyMessage =>
      'Upcoming premium dues and renewals will appear here.';

  @override
  String get moreEmptyTitle => 'More is on the way';

  @override
  String get moreEmptyMessage =>
      'Your profile, agency codes, insurer quick links and settings will live here.';
}
