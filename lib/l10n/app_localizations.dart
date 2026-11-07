import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'BInOne'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get navClients;

  /// No description provided for @navPolicies.
  ///
  /// In en, this message translates to:
  /// **'Policies'**
  String get navPolicies;

  /// No description provided for @navDues.
  ///
  /// In en, this message translates to:
  /// **'Dues'**
  String get navDues;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get validationRequired;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your internet connection and try again.'**
  String get errorNoConnection;

  /// No description provided for @dashboardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to BInOne'**
  String get dashboardEmptyTitle;

  /// No description provided for @dashboardEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your dues, renewals and commissions will appear here once you add clients and policies.'**
  String get dashboardEmptyMessage;

  /// No description provided for @dashboardFirstCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your codes'**
  String get dashboardFirstCodeTitle;

  /// No description provided for @dashboardFirstCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the agency, partner or POSP codes you sell under. Clients and policies come next.'**
  String get dashboardFirstCodeMessage;

  /// No description provided for @dashboardFirstCodeAction.
  ///
  /// In en, this message translates to:
  /// **'Add your first code'**
  String get dashboardFirstCodeAction;

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @clientsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No clients yet'**
  String get clientsEmptyTitle;

  /// No description provided for @clientsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first client. Their family and policies will show together.'**
  String get clientsEmptyMessage;

  /// No description provided for @clientsNeedCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a code first'**
  String get clientsNeedCodeTitle;

  /// No description provided for @clientsNeedCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Every client is linked to a code you sell under. Add your codes, then come back to add clients.'**
  String get clientsNeedCodeMessage;

  /// No description provided for @clientsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get clientsAdd;

  /// No description provided for @clientsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name or mobile'**
  String get clientsSearch;

  /// No description provided for @clientsAllCodes.
  ///
  /// In en, this message translates to:
  /// **'All codes'**
  String get clientsAllCodes;

  /// No description provided for @clientsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No clients match your search.'**
  String get clientsNoMatch;

  /// No description provided for @clientFamilyOf.
  ///
  /// In en, this message translates to:
  /// **'Family of {name}'**
  String clientFamilyOf(String name);

  /// No description provided for @clientFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get clientFormAddTitle;

  /// No description provided for @clientFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit client'**
  String get clientFormEditTitle;

  /// No description provided for @clientFormName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get clientFormName;

  /// No description provided for @clientFormMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get clientFormMobile;

  /// No description provided for @clientFormMobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number'**
  String get clientFormMobileInvalid;

  /// No description provided for @clientFormDob.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get clientFormDob;

  /// No description provided for @clientFormDobHint.
  ///
  /// In en, this message translates to:
  /// **'DD-MM-YYYY'**
  String get clientFormDobHint;

  /// No description provided for @clientFormDobInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a real date of birth as DD-MM-YYYY'**
  String get clientFormDobInvalid;

  /// No description provided for @clientFormDobPick.
  ///
  /// In en, this message translates to:
  /// **'Pick from calendar'**
  String get clientFormDobPick;

  /// No description provided for @clientFormCodes.
  ///
  /// In en, this message translates to:
  /// **'Codes this client is under'**
  String get clientFormCodes;

  /// No description provided for @clientFormCodesRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one code'**
  String get clientFormCodesRequired;

  /// No description provided for @clientFormJoiningFamily.
  ///
  /// In en, this message translates to:
  /// **'Joining the family of {name}'**
  String clientFormJoiningFamily(String name);

  /// No description provided for @clientFormRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation to {name}'**
  String clientFormRelation(String name);

  /// No description provided for @clientFormMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details (optional)'**
  String get clientFormMoreDetails;

  /// No description provided for @clientFormEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get clientFormEmail;

  /// No description provided for @clientFormEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get clientFormEmailInvalid;

  /// No description provided for @clientFormAddress.
  ///
  /// In en, this message translates to:
  /// **'Address (house, street, area)'**
  String get clientFormAddress;

  /// No description provided for @clientFormCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get clientFormCity;

  /// No description provided for @clientFormPinCode.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get clientFormPinCode;

  /// No description provided for @clientFormPinCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 6-digit PIN code'**
  String get clientFormPinCodeInvalid;

  /// No description provided for @clientFormOccupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get clientFormOccupation;

  /// No description provided for @clientFormIncome.
  ///
  /// In en, this message translates to:
  /// **'Yearly income (₹)'**
  String get clientFormIncome;

  /// No description provided for @clientFormPan.
  ///
  /// In en, this message translates to:
  /// **'PAN'**
  String get clientFormPan;

  /// No description provided for @clientFormPanInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter PAN like ABCDE1234F'**
  String get clientFormPanInvalid;

  /// No description provided for @clientFormAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number'**
  String get clientFormAadhaar;

  /// No description provided for @clientFormAadhaarInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 12-digit Aadhaar number'**
  String get clientFormAadhaarInvalid;

  /// No description provided for @clientFormChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get clientFormChange;

  /// No description provided for @clientFormConsent.
  ///
  /// In en, this message translates to:
  /// **'The client agreed to share these details and have them stored in BInOne'**
  String get clientFormConsent;

  /// No description provided for @clientFormConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'The client\'s consent is needed to save their details'**
  String get clientFormConsentRequired;

  /// No description provided for @clientFormConsentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Consent recorded on {date}'**
  String clientFormConsentRecorded(String date);

  /// No description provided for @clientFormDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete client'**
  String get clientFormDelete;

  /// No description provided for @clientFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this client?'**
  String get clientFormDeleteTitle;

  /// No description provided for @clientFormDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} and their details will be removed.'**
  String clientFormDeleteMessage(String name);

  /// No description provided for @clientFormDeleteBlocked.
  ///
  /// In en, this message translates to:
  /// **'{name} is the head of a family. Make someone else the head, or remove the members, before deleting.'**
  String clientFormDeleteBlocked(String name);

  /// No description provided for @clientNotFound.
  ///
  /// In en, this message translates to:
  /// **'This client no longer exists.'**
  String get clientNotFound;

  /// No description provided for @clientDetailsCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get clientDetailsCall;

  /// No description provided for @clientDetailsWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get clientDetailsWhatsApp;

  /// No description provided for @clientDetailsCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that app on this phone.'**
  String get clientDetailsCouldNotOpen;

  /// No description provided for @clientDetailsAge.
  ///
  /// In en, this message translates to:
  /// **'Age {age} · Born {date}'**
  String clientDetailsAge(int age, String date);

  /// No description provided for @clientDetailsCodes.
  ///
  /// In en, this message translates to:
  /// **'Codes'**
  String get clientDetailsCodes;

  /// No description provided for @clientDetailsDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get clientDetailsDetails;

  /// No description provided for @clientDetailsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit client'**
  String get clientDetailsEdit;

  /// No description provided for @familyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familyTitle;

  /// No description provided for @familyNone.
  ///
  /// In en, this message translates to:
  /// **'Not part of a family yet. Add family members to see a household\'s policies together.'**
  String get familyNone;

  /// No description provided for @familyHead.
  ///
  /// In en, this message translates to:
  /// **'Head of family'**
  String get familyHead;

  /// No description provided for @familyRelationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Relation not set'**
  String get familyRelationNotSet;

  /// No description provided for @familyAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add family member'**
  String get familyAddMember;

  /// No description provided for @familyAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add a new client'**
  String get familyAddNew;

  /// No description provided for @familyChooseExisting.
  ///
  /// In en, this message translates to:
  /// **'Or choose an existing client'**
  String get familyChooseExisting;

  /// No description provided for @familyNoneFree.
  ///
  /// In en, this message translates to:
  /// **'All your other clients are already in a family.'**
  String get familyNoneFree;

  /// No description provided for @familyChangeRelation.
  ///
  /// In en, this message translates to:
  /// **'Change relation'**
  String get familyChangeRelation;

  /// No description provided for @familyMakeHead.
  ///
  /// In en, this message translates to:
  /// **'Make head of family'**
  String get familyMakeHead;

  /// No description provided for @familyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from family'**
  String get familyRemove;

  /// No description provided for @familyRelationTitle.
  ///
  /// In en, this message translates to:
  /// **'How is {name} related to {head}?'**
  String familyRelationTitle(String name, String head);

  /// No description provided for @familyRelationSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get familyRelationSkip;

  /// No description provided for @relationSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse (husband/wife)'**
  String get relationSpouse;

  /// No description provided for @relationSon.
  ///
  /// In en, this message translates to:
  /// **'Son'**
  String get relationSon;

  /// No description provided for @relationDaughter.
  ///
  /// In en, this message translates to:
  /// **'Daughter'**
  String get relationDaughter;

  /// No description provided for @relationFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relationFather;

  /// No description provided for @relationMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relationMother;

  /// No description provided for @relationBrother.
  ///
  /// In en, this message translates to:
  /// **'Brother'**
  String get relationBrother;

  /// No description provided for @relationSister.
  ///
  /// In en, this message translates to:
  /// **'Sister'**
  String get relationSister;

  /// No description provided for @relationDaughterInLaw.
  ///
  /// In en, this message translates to:
  /// **'Daughter-in-law'**
  String get relationDaughterInLaw;

  /// No description provided for @relationSonInLaw.
  ///
  /// In en, this message translates to:
  /// **'Son-in-law'**
  String get relationSonInLaw;

  /// No description provided for @relationGrandson.
  ///
  /// In en, this message translates to:
  /// **'Grandson'**
  String get relationGrandson;

  /// No description provided for @relationGranddaughter.
  ///
  /// In en, this message translates to:
  /// **'Granddaughter'**
  String get relationGranddaughter;

  /// No description provided for @relationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get relationOther;

  /// No description provided for @policiesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No policies yet'**
  String get policiesEmptyTitle;

  /// No description provided for @policiesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Policies from every insurance company will appear here in one list.'**
  String get policiesEmptyMessage;

  /// No description provided for @duesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get duesEmptyTitle;

  /// No description provided for @duesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Upcoming premium dues and renewals will appear here.'**
  String get duesEmptyMessage;

  /// No description provided for @moreMyCodes.
  ///
  /// In en, this message translates to:
  /// **'My codes'**
  String get moreMyCodes;

  /// No description provided for @moreMyCodesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Agency, partner and POSP codes you sell under'**
  String get moreMyCodesSubtitle;

  /// No description provided for @codesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No codes yet'**
  String get codesEmptyTitle;

  /// No description provided for @codesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the agency, partner or POSP codes you sell policies under.'**
  String get codesEmptyMessage;

  /// No description provided for @codesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add code'**
  String get codesAdd;

  /// No description provided for @codeTypeAgent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get codeTypeAgent;

  /// No description provided for @codeTypePartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get codeTypePartner;

  /// No description provided for @codeTypePosp.
  ///
  /// In en, this message translates to:
  /// **'POSP'**
  String get codeTypePosp;

  /// No description provided for @codeTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get codeTypeOther;

  /// No description provided for @codeHolderSelf.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get codeHolderSelf;

  /// No description provided for @codeHolderFamily.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get codeHolderFamily;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} · {number}'**
  String codeTitle(String type, String number);

  /// No description provided for @codeHolderFamilyLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} ({relation})'**
  String codeHolderFamilyLabel(String name, String relation);

  /// No description provided for @codeFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add code'**
  String get codeFormAddTitle;

  /// No description provided for @codeFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit code'**
  String get codeFormEditTitle;

  /// No description provided for @codeFormCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get codeFormCompany;

  /// No description provided for @codeFormCompanyHint.
  ///
  /// In en, this message translates to:
  /// **'Choose company'**
  String get codeFormCompanyHint;

  /// No description provided for @codeFormCompanyRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a company'**
  String get codeFormCompanyRequired;

  /// No description provided for @codeFormType.
  ///
  /// In en, this message translates to:
  /// **'Type of code'**
  String get codeFormType;

  /// No description provided for @codeFormNumber.
  ///
  /// In en, this message translates to:
  /// **'Code number'**
  String get codeFormNumber;

  /// No description provided for @codeFormHolder.
  ///
  /// In en, this message translates to:
  /// **'Whose code is this?'**
  String get codeFormHolder;

  /// No description provided for @codeFormHolderName.
  ///
  /// In en, this message translates to:
  /// **'Family member\'s name'**
  String get codeFormHolderName;

  /// No description provided for @codeFormHolderRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation (e.g. Wife, Son)'**
  String get codeFormHolderRelation;

  /// No description provided for @codeFormNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get codeFormNote;

  /// No description provided for @codeFormNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Under XYZ broker'**
  String get codeFormNoteHint;

  /// No description provided for @codeFormDuplicate.
  ///
  /// In en, this message translates to:
  /// **'You already have this code for {company}.'**
  String codeFormDuplicate(String company);

  /// No description provided for @codeFormDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete code'**
  String get codeFormDelete;

  /// No description provided for @codeFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this code?'**
  String get codeFormDeleteTitle;

  /// No description provided for @codeFormDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'{company} · {number} will be removed.'**
  String codeFormDeleteMessage(String company, String number);

  /// No description provided for @codeFormDeleteBlocked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 client is} other{{count} clients are}} under this code. Remove the code from them before deleting it.'**
  String codeFormDeleteBlocked(int count);

  /// No description provided for @codeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This code no longer exists.'**
  String get codeNotFound;

  /// No description provided for @codeShortLabel.
  ///
  /// In en, this message translates to:
  /// **'{company} · {number}'**
  String codeShortLabel(String company, String number);

  /// No description provided for @companyPickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search company'**
  String get companyPickerSearch;

  /// No description provided for @companyPickerUseTyped.
  ///
  /// In en, this message translates to:
  /// **'Use \"{name}\"'**
  String companyPickerUseTyped(String name);

  /// No description provided for @companyPickerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching company. Type the full name to add it.'**
  String get companyPickerNoResults;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
