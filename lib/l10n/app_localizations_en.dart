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
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionSave => 'Save';

  @override
  String get validationRequired => 'Required';

  @override
  String get errorNoConnection =>
      'Couldn\'t reach the server. Check your internet connection and try again.';

  @override
  String get dashboardEmptyTitle => 'Welcome to BInOne';

  @override
  String get dashboardEmptyMessage =>
      'Your dues, renewals and commissions will appear here once you add clients and policies.';

  @override
  String get dashboardFirstCodeTitle => 'Start with your codes';

  @override
  String get dashboardFirstCodeMessage =>
      'Add the agency, partner or POSP codes you sell under. Clients and policies come next.';

  @override
  String get dashboardFirstCodeAction => 'Add your first code';

  @override
  String get actionOk => 'OK';

  @override
  String get clientsEmptyTitle => 'No clients yet';

  @override
  String get clientsEmptyMessage =>
      'Add your first client. Their family and policies will show together.';

  @override
  String get clientsNeedCodeTitle => 'Add a code first';

  @override
  String get clientsNeedCodeMessage =>
      'Every client is linked to a code you sell under. Add your codes, then come back to add clients.';

  @override
  String get clientsAdd => 'Add client';

  @override
  String get clientsSearch => 'Search name or mobile';

  @override
  String get clientsAllCodes => 'All codes';

  @override
  String get clientsNoMatch => 'No clients match your search.';

  @override
  String clientFamilyOf(String name) {
    return 'Family of $name';
  }

  @override
  String get clientFormAddTitle => 'Add client';

  @override
  String get clientFormEditTitle => 'Edit client';

  @override
  String get clientFormName => 'Full name';

  @override
  String get clientFormMobile => 'Mobile number';

  @override
  String get clientFormMobileInvalid => 'Enter a 10-digit mobile number';

  @override
  String get clientFormDob => 'Date of birth';

  @override
  String get clientFormDobHint => 'DD-MM-YYYY';

  @override
  String get clientFormDobInvalid => 'Enter a real date of birth as DD-MM-YYYY';

  @override
  String get clientFormDobPick => 'Pick from calendar';

  @override
  String get clientFormCodes => 'Codes this client is under';

  @override
  String get clientFormCodesRequired => 'Choose at least one code';

  @override
  String clientFormJoiningFamily(String name) {
    return 'Joining the family of $name';
  }

  @override
  String clientFormRelation(String name) {
    return 'Relation to $name';
  }

  @override
  String get clientFormMoreDetails => 'More details (optional)';

  @override
  String get clientFormEmail => 'Email';

  @override
  String get clientFormEmailInvalid => 'Enter a valid email';

  @override
  String get clientFormAddress => 'Address (house, street, area)';

  @override
  String get clientFormCity => 'City';

  @override
  String get clientFormPinCode => 'PIN code';

  @override
  String get clientFormPinCodeInvalid => 'Enter a 6-digit PIN code';

  @override
  String get clientFormOccupation => 'Occupation';

  @override
  String get clientFormIncome => 'Yearly income (₹)';

  @override
  String get clientFormPan => 'PAN';

  @override
  String get clientFormPanInvalid => 'Enter PAN like ABCDE1234F';

  @override
  String get clientFormAadhaar => 'Aadhaar number';

  @override
  String get clientFormAadhaarInvalid => 'Enter the 12-digit Aadhaar number';

  @override
  String get clientFormChange => 'Change';

  @override
  String get clientFormConsent =>
      'The client agreed to share these details and have them stored in BInOne';

  @override
  String get clientFormConsentRequired =>
      'The client\'s consent is needed to save their details';

  @override
  String clientFormConsentRecorded(String date) {
    return 'Consent recorded on $date';
  }

  @override
  String get clientFormDelete => 'Delete client';

  @override
  String get clientFormDeleteTitle => 'Delete this client?';

  @override
  String clientFormDeleteMessage(String name) {
    return '$name and their details will be removed.';
  }

  @override
  String clientFormDeleteBlocked(String name) {
    return '$name is the head of a family. Make someone else the head, or remove the members, before deleting.';
  }

  @override
  String get clientNotFound => 'This client no longer exists.';

  @override
  String get clientDetailsCall => 'Call';

  @override
  String get clientDetailsWhatsApp => 'WhatsApp';

  @override
  String get clientDetailsCouldNotOpen =>
      'Couldn\'t open that app on this phone.';

  @override
  String clientDetailsAge(int age, String date) {
    return 'Age $age · Born $date';
  }

  @override
  String get clientDetailsCodes => 'Codes';

  @override
  String get clientDetailsDetails => 'Details';

  @override
  String get clientDetailsEdit => 'Edit client';

  @override
  String get familyTitle => 'Family';

  @override
  String get familyNone =>
      'Not part of a family yet. Add family members to see a household\'s policies together.';

  @override
  String get familyHead => 'Head of family';

  @override
  String get familyRelationNotSet => 'Relation not set';

  @override
  String get familyAddMember => 'Add family member';

  @override
  String get familyAddNew => 'Add a new client';

  @override
  String get familyChooseExisting => 'Or choose an existing client';

  @override
  String get familyNoneFree =>
      'All your other clients are already in a family.';

  @override
  String get familyChangeRelation => 'Change relation';

  @override
  String get familyMakeHead => 'Make head of family';

  @override
  String get familyRemove => 'Remove from family';

  @override
  String familyRelationTitle(String name, String head) {
    return 'How is $name related to $head?';
  }

  @override
  String get familyRelationSkip => 'Skip';

  @override
  String get relationSpouse => 'Spouse (husband/wife)';

  @override
  String get relationSon => 'Son';

  @override
  String get relationDaughter => 'Daughter';

  @override
  String get relationFather => 'Father';

  @override
  String get relationMother => 'Mother';

  @override
  String get relationBrother => 'Brother';

  @override
  String get relationSister => 'Sister';

  @override
  String get relationDaughterInLaw => 'Daughter-in-law';

  @override
  String get relationSonInLaw => 'Son-in-law';

  @override
  String get relationGrandson => 'Grandson';

  @override
  String get relationGranddaughter => 'Granddaughter';

  @override
  String get relationOther => 'Other';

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
  String get moreMyCodes => 'My codes';

  @override
  String get moreMyCodesSubtitle =>
      'Agency, partner and POSP codes you sell under';

  @override
  String get codesEmptyTitle => 'No codes yet';

  @override
  String get codesEmptyMessage =>
      'Add the agency, partner or POSP codes you sell policies under.';

  @override
  String get codesAdd => 'Add code';

  @override
  String get codeTypeAgent => 'Agent';

  @override
  String get codeTypePartner => 'Partner';

  @override
  String get codeTypePosp => 'POSP';

  @override
  String get codeTypeOther => 'Other';

  @override
  String get codeHolderSelf => 'Me';

  @override
  String get codeHolderFamily => 'Family member';

  @override
  String codeTitle(String type, String number) {
    return '$type · $number';
  }

  @override
  String codeHolderFamilyLabel(String name, String relation) {
    return '$name ($relation)';
  }

  @override
  String get codeFormAddTitle => 'Add code';

  @override
  String get codeFormEditTitle => 'Edit code';

  @override
  String get codeFormCompany => 'Company';

  @override
  String get codeFormCompanyHint => 'Choose company';

  @override
  String get codeFormCompanyRequired => 'Choose a company';

  @override
  String get codeFormType => 'Type of code';

  @override
  String get codeFormNumber => 'Code number';

  @override
  String get codeFormHolder => 'Whose code is this?';

  @override
  String get codeFormHolderName => 'Family member\'s name';

  @override
  String get codeFormHolderRelation => 'Relation (e.g. Wife, Son)';

  @override
  String get codeFormNote => 'Note (optional)';

  @override
  String get codeFormNoteHint => 'e.g. Under XYZ broker';

  @override
  String codeFormDuplicate(String company) {
    return 'You already have this code for $company.';
  }

  @override
  String get codeFormDelete => 'Delete code';

  @override
  String get codeFormDeleteTitle => 'Delete this code?';

  @override
  String codeFormDeleteMessage(String company, String number) {
    return '$company · $number will be removed.';
  }

  @override
  String codeFormDeleteBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients are',
      one: '1 client is',
    );
    return '$_temp0 under this code. Remove the code from them before deleting it.';
  }

  @override
  String get codeNotFound => 'This code no longer exists.';

  @override
  String codeShortLabel(String company, String number) {
    return '$company · $number';
  }

  @override
  String get companyPickerSearch => 'Search company';

  @override
  String companyPickerUseTyped(String name) {
    return 'Use \"$name\"';
  }

  @override
  String get companyPickerNoResults =>
      'No matching company. Type the full name to add it.';
}
