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
  String get dashboardGreetingMorning => 'Good morning';

  @override
  String get dashboardGreetingAfternoon => 'Good afternoon';

  @override
  String get dashboardGreetingEvening => 'Good evening';

  @override
  String homeNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things need you today',
      one: '1 thing needs you today',
      zero: 'Nothing needs you today',
    );
    return '$_temp0';
  }

  @override
  String get homeTileToday => 'Today';

  @override
  String get homeTileInGrace => 'In grace';

  @override
  String get backAgainToExit => 'Press back again to exit';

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
  String get clientsAdd => 'Add client';

  @override
  String get savedClient => 'Client saved';

  @override
  String savedClientNew(String name) {
    return '$name added to your clients';
  }

  @override
  String get savedPolicy => 'Policy saved';

  @override
  String get savedPolicyNew => 'Policy added. Dues and reminders are on.';

  @override
  String get savedCode => 'Code saved';

  @override
  String clientsPolicyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count policies',
      one: '1 policy',
      zero: 'No policies',
    );
    return '$_temp0';
  }

  @override
  String listShowing(int shown, int total) {
    return 'Showing $shown of $total';
  }

  @override
  String get clientsSearch => 'Search name or mobile';

  @override
  String get clientsAllCodes => 'All sources';

  @override
  String get clientsAllClasses => 'All classes';

  @override
  String clientClassLabel(String name) {
    return 'Class $name';
  }

  @override
  String get clientsNoMatch => 'No clients match your search.';

  @override
  String get sourceOnline => 'Online';

  @override
  String get sourceOtherAgent => 'Another agent';

  @override
  String clientFamilyOf(String name) {
    return 'Family of $name';
  }

  @override
  String clientsFamilyOfCount(int count) {
    return 'Family of $count';
  }

  @override
  String clientsHeaderCounts(int clients, int families) {
    String _temp0 = intl.Intl.pluralLogic(
      clients,
      locale: localeName,
      other: '$clients clients',
      one: '1 client',
    );
    String _temp1 = intl.Intl.pluralLogic(
      families,
      locale: localeName,
      other: '$families families',
      one: '1 family',
      zero: 'no families',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientsBadgeDue => 'Due';

  @override
  String get clientsBadgeGrace => 'Grace';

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
  String clientFormUseHeadMobile(String name, String mobile) {
    return 'Use $name\'s number ($mobile)';
  }

  @override
  String get clientFormDobInvalid => 'Enter a real date of birth as DD-MM-YYYY';

  @override
  String get clientFormDobPick => 'Pick from calendar';

  @override
  String clientFormJoiningFamily(String name) {
    return 'Joining the family of $name';
  }

  @override
  String clientFormRelation(String name) {
    return 'Relation to $name';
  }

  @override
  String get clientFormGender => 'Gender';

  @override
  String get clientFormGenderRequired => 'Choose a gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get clientFormClass => 'Client class (optional)';

  @override
  String get clientFormRemarks => 'Remarks (only you can see these)';

  @override
  String get clientFormRemarksHint =>
      'e.g. Prefers calls after 6 pm; planning child\'s education policy';

  @override
  String get clientFormFatherName => 'Father\'s name';

  @override
  String get clientFormMotherName => 'Mother\'s name';

  @override
  String get clientFormSpouseName => 'Husband/Wife\'s name';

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
  String clientFormDeleteHasPolicies(String name) {
    return '$name has policies. Delete those policies before deleting the client.';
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
  String get clientFormBasic => 'Basic details';

  @override
  String get clientFormRanking => 'Class & your note';

  @override
  String get clientDetailsRelatives => 'Parents & spouse';

  @override
  String get clientDetailsContact => 'Contact & address';

  @override
  String get clientDetailsWork => 'Work & income';

  @override
  String get clientDetailsIds => 'ID documents';

  @override
  String get clientDetailsEdit => 'Edit client';

  @override
  String get familyTitle => 'Family';

  @override
  String get followUpShort => 'Follow-up';

  @override
  String get clientScan => 'Scan';

  @override
  String get clientScanNew => 'New policy from a document';

  @override
  String get clientScanNewHelp =>
      'Photo or PDF — the form opens filled in for this client';

  @override
  String get clientScanUpdate => 'Or update one of their policies';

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
  String get familyChooseExisting => 'Or search your clients';

  @override
  String get familyNoMatch => 'No client matches.';

  @override
  String familyNowIn(String name) {
    return 'Now in $name\'s family — will be moved';
  }

  @override
  String get familyHeadElsewhere =>
      'Heads another family — move its members first';

  @override
  String familyMoveTitle(String name) {
    return 'Move $name?';
  }

  @override
  String familyMoveMessage(String name, String from, String to) {
    return '$name is in $from\'s family now. Move them to $to\'s family?';
  }

  @override
  String get familyMoveAction => 'Move';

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
      'Open a client and tap \"Add policy\". Policies from every company will appear here in one list.';

  @override
  String get policiesGoToClients => 'Go to clients';

  @override
  String get policiesSearch => 'Search policy no., client or company';

  @override
  String get policiesAllTypes => 'All types';

  @override
  String get policiesNoMatch => 'No policies match your search.';

  @override
  String policyTileTitle(String company, String number) {
    return '$company · $number';
  }

  @override
  String policyNextDue(String date) {
    return 'Next due $date';
  }

  @override
  String policyPremiumEvery(String amount, String mode) {
    return '$amount $mode';
  }

  @override
  String policyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get policyTypeLife => 'Life';

  @override
  String get policyTypeHealth => 'Health';

  @override
  String get policyTypeMotor => 'Motor';

  @override
  String get policyTypeOther => 'Other';

  @override
  String get payTypeRegular => 'Regular pay';

  @override
  String get payTypeLimited => 'Limited pay';

  @override
  String get payTypeSingle => 'Single pay';

  @override
  String get modeYearly => 'Yearly';

  @override
  String get modeHalfYearly => 'Half-yearly';

  @override
  String get modeQuarterly => 'Quarterly';

  @override
  String get modeMonthly => 'Monthly';

  @override
  String get statusInForce => 'In force';

  @override
  String get statusLapsed => 'Lapsed';

  @override
  String get statusPaidUp => 'Paid-up';

  @override
  String get statusMatured => 'Matured';

  @override
  String get statusSurrendered => 'Surrendered';

  @override
  String get statusClaimed => 'Claimed';

  @override
  String get policyFormAddTitle => 'Add policy';

  @override
  String get policyFormEditTitle => 'Edit policy';

  @override
  String policyFormProposer(String name) {
    return 'Proposer (pays the premium): $name';
  }

  @override
  String get policyFormNumber => 'Policy number *';

  @override
  String get policyFormPlan => 'Plan name / number (optional)';

  @override
  String get policyFormType => 'Policy type';

  @override
  String get policyFormInsured => 'Insured person';

  @override
  String get policyFormInsuredSame => 'Same as proposer';

  @override
  String get policyFormInsuredOther => 'Someone else';

  @override
  String get policyFormInsuredPick => 'Insured person *';

  @override
  String get policyFormStartDate => 'Start date (DOC) *';

  @override
  String get policyFormSumAssured => 'Sum assured (₹, optional)';

  @override
  String get policyFormSumInsured => 'Sum insured (₹, optional)';

  @override
  String get policyFormCurrentValues => 'Current values (from statement)';

  @override
  String get policyFormBonus => 'Bonus accrued (₹)';

  @override
  String get policyFormLoan => 'Loan taken (₹)';

  @override
  String get policyFormSurrenderValue => 'Surrender value (₹)';

  @override
  String get payoutPatternButton => 'Fill by pattern';

  @override
  String get payoutPatternTitle => 'Fill payouts by pattern';

  @override
  String get payoutPatternHelp =>
      'For example: after 5 years, then every 5 years, 15% of sum assured. You can still edit each payout afterwards.';

  @override
  String get payoutPatternFirst => 'First payout after (years)';

  @override
  String get payoutPatternEvery => 'Then every (years)';

  @override
  String get payoutPatternPercent => '% of sum assured each time';

  @override
  String get payoutPatternNeeds =>
      'Enter the start date, policy term and sum assured first.';

  @override
  String get policyDetailsSumInsured => 'Sum insured';

  @override
  String get policyDetailsValuesAsOn => 'Values as on';

  @override
  String get policyFormPremium => 'Premium per instalment (₹) *';

  @override
  String get policyFormPremiumSingle => 'Single premium (₹) *';

  @override
  String get policyFormAmountInvalid => 'Enter an amount like 25000 or 4962.50';

  @override
  String get policyFormPayType => 'Premium payment';

  @override
  String get policyFormMode => 'Pays every';

  @override
  String get policyFormModeRequired => 'Choose how often premiums are paid';

  @override
  String get policyFormPpt => 'Premium paying term (years) *';

  @override
  String get policyFormTerm => 'Policy term (years)';

  @override
  String get policyFormYearsInvalid => 'Enter years from 1 to 100';

  @override
  String get policyFormPptTooLong => 'Can\'t be longer than the policy term';

  @override
  String get policyFormPptSameAsTerm =>
      'Same as the policy term — that\'s Regular pay';

  @override
  String get policyFormPptHelp => 'Must be shorter than the policy term';

  @override
  String get policyFormSwitchToRegular => 'Switch to Regular pay';

  @override
  String get policyFormMaturityType => 'Maturity amount';

  @override
  String get maturityGuaranteed => 'Guaranteed';

  @override
  String get maturityNonGuaranteed => 'Non-guaranteed';

  @override
  String get policyFormMaturityGuaranteed =>
      'Guaranteed maturity amount (₹, optional)';

  @override
  String get policyFormMaturityAt4 => 'At 4% a year (₹, from the illustration)';

  @override
  String get policyFormMaturityAt8 => 'At 8% a year (₹, from the illustration)';

  @override
  String get policyFormPensionAmount => 'Pension amount (₹, optional)';

  @override
  String get policyFormPensionFrequency => 'Pension paid every';

  @override
  String get policyFormPensionStart => 'Pension starts on (optional)';

  @override
  String get policyFormCompany => 'Company *';

  @override
  String get policyFormKind => 'Plan kind *';

  @override
  String get policyFormKindRequired => 'Choose the plan kind';

  @override
  String get policyFormKindSearch => 'Search or type a plan kind';

  @override
  String get policyFormProposerLabel => 'Proposer (pays the premium) *';

  @override
  String get policyFormChooseClient => 'Choose a client';

  @override
  String get policyFormRequiredHint => 'Fields marked * are required.';

  @override
  String get policyFormSectionPeople => 'People';

  @override
  String get policyFormSectionPlan => 'Plan';

  @override
  String get policyFormSectionPremium => 'Premium';

  @override
  String get policyFormSectionCover => 'Cover & maturity';

  @override
  String get policyFormSectionStatus => 'Status & notes';

  @override
  String get accountSafeShort =>
      'Saved online — sign in on any phone to get it back';

  @override
  String get exportHelp => 'Your own copy: clients, policies, payments, claims';

  @override
  String get moreBusiness => 'Business';

  @override
  String get tabDetails => 'Details';

  @override
  String get tabDocs => 'Docs';

  @override
  String get paymentsNoSchedule => 'Single premium — nothing more to pay.';

  @override
  String get documentsSoon =>
      'Policy PDFs and photos will be kept here once document scanning is on.';

  @override
  String get policyDetailsNominee => 'Nominee';

  @override
  String get policyDetailsPlanTitle => 'Plan';

  @override
  String get factNextDue => 'Next due';

  @override
  String get factExpires => 'Expires';

  @override
  String tabPayments(int count) {
    return 'Paid · $count';
  }

  @override
  String tabClaims(int count) {
    return 'Claims · $count';
  }

  @override
  String policyNumberLine(String number) {
    return 'No. $number';
  }

  @override
  String get agendaToday => 'Today';

  @override
  String get agendaDueToday => 'Due today';

  @override
  String get quickAddTitle => 'Add';

  @override
  String get quickAddPolicy => 'Add policy';

  @override
  String get quickAddPolicyHelp => 'Pick the client, then fill in the policy';

  @override
  String get quickAddFollowUp => 'Follow-up';

  @override
  String get quickAddFollowUpHelp =>
      'Remind me to call a client or a new person';

  @override
  String get quickAddImportHelp => 'Bring in your existing book from Excel';

  @override
  String get quickAddScan => 'Scan policy document';

  @override
  String get quickAddScanHelp =>
      'Photo or PDF of the policy fills the form for you';

  @override
  String get quickAddWhoseClient => 'Whose policy? Search client';

  @override
  String get followUpNew => 'New follow-up';

  @override
  String agendaBirthday(int age) {
    return 'Birthday · turns $age';
  }

  @override
  String get occasionGreet => 'Send greeting on WhatsApp';

  @override
  String greetBirthdayEn(String name) {
    return 'Happy birthday, $name ji! 🎂 Wishing you good health, happiness and a wonderful year ahead.';
  }

  @override
  String greetBirthdayHi(String name) {
    return 'जन्मदिन की हार्दिक शुभकामनाएँ, $name जी! 🎂 आपका आने वाला साल स्वस्थ, खुशहाल और शानदार हो।';
  }

  @override
  String get followUpsTitle => 'Follow-ups';

  @override
  String get followUpsNone =>
      'Nothing to follow up. When someone says \"call me next week\", add it here.';

  @override
  String get followUpAddForClient => 'Remind me to follow up';

  @override
  String get followUpEdit => 'Follow-up';

  @override
  String get followUpSaved => 'Follow-up saved';

  @override
  String get followUpClient => 'Client';

  @override
  String get followUpNewPerson => 'New person';

  @override
  String followUpProspect(String name) {
    return '$name (new)';
  }

  @override
  String get followUpNote => 'About';

  @override
  String get followUpNoteHint => 'e.g. Term plan quote, renewal talk';

  @override
  String get followUpDate => 'When';

  @override
  String get followUpToday => 'Today';

  @override
  String get followUpTomorrow => 'Tomorrow';

  @override
  String get followUpIn3Days => 'In 3 days';

  @override
  String get followUpNextWeek => 'Next week';

  @override
  String followUpOverdue(String date) {
    return 'Was due $date';
  }

  @override
  String get followUpDone => 'Done';

  @override
  String get duesShare => 'Share list';

  @override
  String duesShareTitle(String date) {
    return 'Premium dues — $date';
  }

  @override
  String get morningTitle => 'Good morning — today in BInOne';

  @override
  String morningDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count premiums due today',
      one: '1 premium due today',
    );
    return '$_temp0';
  }

  @override
  String morningLapsing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lapse today',
      one: '1 lapses today',
    );
    return '$_temp0';
  }

  @override
  String morningInGrace(int count) {
    return '$count in grace';
  }

  @override
  String morningFollowUps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count follow-ups',
      one: '1 follow-up',
    );
    return '$_temp0';
  }

  @override
  String morningOccasions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count birthdays or anniversaries',
      one: '1 birthday or anniversary',
    );
    return '$_temp0';
  }

  @override
  String get loginWhy =>
      'Sign in with your mobile number. Your clients and policies stay safe and come back on any phone you sign in on.';

  @override
  String get loginKeepData =>
      'You\'ve been using BInOne without signing in. Add your mobile number now so your data stays safe even if this phone is lost.';

  @override
  String get loginPhone => 'Your mobile number';

  @override
  String get loginSendCode => 'Send code';

  @override
  String loginCodeSent(String number) {
    return 'Enter the 6-digit code sent to $number';
  }

  @override
  String get loginCode => '6-digit code';

  @override
  String get loginCodeInvalid => 'Enter the 6 digits from the SMS';

  @override
  String get loginVerify => 'Verify and continue';

  @override
  String get loginChangeNumber => 'Change number';

  @override
  String get loginWrongCode =>
      'That code didn\'t match. Check the SMS and try again.';

  @override
  String get loginTooManyTries =>
      'Too many tries. Please wait a while and try again.';

  @override
  String get loginFailed => 'Couldn\'t sign in. Please try again.';

  @override
  String get loginNotEnabled =>
      'Sign-in by SMS isn\'t switched on for this app yet. (Firebase console: enable Phone sign-in and allow India under SMS region policy.)';

  @override
  String get accountTitle => 'Your account';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutTitle => 'Sign out?';

  @override
  String get accountSignOutMessage =>
      'Your data stays saved online. Sign in again with the same number to see it.';

  @override
  String get dataTitle => 'Your data';

  @override
  String get exportButton => 'Export my data to Excel';

  @override
  String get exportShareText => 'BInOne data export';

  @override
  String get exportFailed => 'Couldn\'t make the Excel file. Please try again.';

  @override
  String get exportClientsSheet => 'Clients';

  @override
  String get exportPoliciesSheet => 'Policies';

  @override
  String get exportPaymentsSheet => 'Payments';

  @override
  String get exportFamilyHead => 'Family head';

  @override
  String get exportRelation => 'Relation';

  @override
  String get exportConsent => 'Consent recorded';

  @override
  String get exportKind => 'Plan kind';

  @override
  String get exportCover => 'Cover (sum assured / insured / IDV)';

  @override
  String get exportStatus => 'Status';

  @override
  String get exportNextDue => 'Next due';

  @override
  String get exportDueDate => 'Due date';

  @override
  String get importTitle => 'Import from Excel';

  @override
  String get importStep1 => '1. Get the template';

  @override
  String get importStep1Help =>
      'One row per policy. Copy-paste from your diary sheet or the insurer\'s list into the \"Policies\" sheet. Columns marked * are needed.';

  @override
  String get importGetTemplate => 'Share template (Excel)';

  @override
  String get importTemplateShareText =>
      'BInOne import template — fill the Policies sheet';

  @override
  String get importStep2 => '2. Choose the filled file';

  @override
  String get importStep2Help =>
      'Pick the .xlsx file (from Google Sheets: File → Download → Excel).';

  @override
  String get importChooseFile => 'Choose Excel file';

  @override
  String get importUnreadable =>
      'Couldn\'t read that file. Save it as .xlsx and try again.';

  @override
  String get importStep3 => '3. Check and import';

  @override
  String importMissingColumns(String columns) {
    return 'These columns are missing: $columns. Use the template\'s headers.';
  }

  @override
  String importSummary(int policies, int clients) {
    String _temp0 = intl.Intl.pluralLogic(
      policies,
      locale: localeName,
      other: '$policies policies',
      one: '1 policy',
    );
    String _temp1 = intl.Intl.pluralLogic(
      clients,
      locale: localeName,
      other: '$clients new clients',
      one: '1 new client',
      zero: 'no new clients',
    );
    return '$_temp0 ready, $_temp1';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows will be skipped:',
      one: '1 row will be skipped:',
    );
    return '$_temp0';
  }

  @override
  String importIssueLine(int row, String problem) {
    return 'Row $row: $problem';
  }

  @override
  String get importFallback => 'Rows without a matching code were sold under';

  @override
  String get importConsent =>
      'These clients agreed to let me keep their details (consent)';

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count policies',
      one: '1 policy',
    );
    return 'Import $_temp0';
  }

  @override
  String importDone(int policies, int clients) {
    String _temp0 = intl.Intl.pluralLogic(
      policies,
      locale: localeName,
      other: '$policies policies',
      one: '1 policy',
    );
    String _temp1 = intl.Intl.pluralLogic(
      clients,
      locale: localeName,
      other: '$clients new clients',
      one: '1 new client',
    );
    return 'Imported $_temp0 and $_temp1';
  }

  @override
  String get importProblemName => 'client name is empty';

  @override
  String get importProblemDob =>
      'date of birth is missing or wrong (DD-MM-YYYY)';

  @override
  String get importProblemCompany => 'company is empty';

  @override
  String get importProblemNumber => 'policy number is empty';

  @override
  String get importProblemType => 'type must be Life, Health, Motor or Other';

  @override
  String get importProblemStart =>
      'start date is missing or wrong (DD-MM-YYYY)';

  @override
  String get importProblemPremium => 'premium is missing or not a number';

  @override
  String get importProblemMode =>
      'mode must be Yearly, Half-yearly, Quarterly, Monthly or Single';

  @override
  String get importProblemPaidUpTo =>
      '\"paid up to\" date is wrong (DD-MM-YYYY)';

  @override
  String get importProblemDuplicate =>
      'this policy number is already in BInOne (or twice in the file)';

  @override
  String get importExampleSheet => 'Example';

  @override
  String get importReadMeSheet => 'Read me';

  @override
  String get importReadMe =>
      'How to fill this file\n1. Put one policy per row in the \"Policies\" sheet. Don\'t change the headers.\n2. Client name, mobile and date of birth are repeated on each of that client\'s policies — BInOne joins them into one client.\n3. Dates as DD-MM-YYYY (e.g. 15-08-1980). Amounts in rupees, commas are fine.\n4. Type: Life, Health, Motor or Other. Mode: Yearly, Half-yearly, Quarterly, Monthly or Single.\n5. \"Premiums paid up to\": leave empty if the client is up to date.\n6. \"Sold under code\": your agency code; leave empty to choose one for all rows while importing.\n7. Families, nominees, health members and motor details can be added in the app afterwards.\nSee the \"Example\" sheet for two filled rows.';

  @override
  String get renew => 'Renew';

  @override
  String get renewTitle => 'Renew policy';

  @override
  String renewCurrentEnds(String date) {
    return 'This term ends on $date. Check what changed, then save — last year is kept in the history.';
  }

  @override
  String get renewNewTerm => 'New term';

  @override
  String get renewStart => 'New term starts on';

  @override
  String renewSwitched(String insurer) {
    return 'Switched from $insurer (ported)';
  }

  @override
  String get renewNumberHelp =>
      'Motor policies usually get a new number every year';

  @override
  String get renewPremium => 'Premium paid for the new term (₹)';

  @override
  String get renewIdvHelp =>
      'IDV usually drops a little every year — copy it from the new schedule';

  @override
  String get renewMotorTitle => 'Claims & NCB';

  @override
  String get renewClaimed => 'Was there a claim this year?';

  @override
  String get renewClaimFound => 'A claim is recorded for this year';

  @override
  String renewNcb(int from, int to) {
    return 'NCB $from% → $to%';
  }

  @override
  String renewPartExpiry(String part) {
    return '$part: new expiry';
  }

  @override
  String get renewPayment => 'Premium payment';

  @override
  String get renewSave => 'Save renewal';

  @override
  String renewDone(String date) {
    return 'Renewed — covered till $date';
  }

  @override
  String bannerRevivable(String date) {
    return 'Usually revivable until $date — check the policy terms';
  }

  @override
  String get claimsTitle => 'Claims';

  @override
  String get claimsNone => 'No claims recorded.';

  @override
  String get claimAdd => 'Add claim';

  @override
  String get claimEdit => 'Update claim';

  @override
  String get claimSaved => 'Claim saved';

  @override
  String get claimDate => 'Date (admission / accident)';

  @override
  String get claimStatus => 'Status';

  @override
  String get claimFiled => 'Filed';

  @override
  String get claimApproved => 'Approved';

  @override
  String get claimSettled => 'Settled';

  @override
  String get claimRejected => 'Rejected';

  @override
  String get claimCashless => 'Cashless';

  @override
  String get claimReimbursement => 'Reimbursement';

  @override
  String get claimFor => 'For (member or vehicle)';

  @override
  String get claimPlace => 'Hospital / garage';

  @override
  String get claimNumber => 'Claim number';

  @override
  String get claimClaimed => 'Amount claimed (₹, optional)';

  @override
  String get claimSettledAmount => 'Amount settled (₹, optional)';

  @override
  String claimClaimedShort(String amount) {
    return 'claimed $amount';
  }

  @override
  String claimSettledShort(String amount) {
    return 'settled $amount';
  }

  @override
  String get historyTitle => 'Past years';

  @override
  String historyCover(String amount) {
    return 'cover $amount';
  }

  @override
  String historyNcb(int percent) {
    return 'NCB $percent%';
  }

  @override
  String historyBonus(String amount) {
    return 'bonus $amount';
  }

  @override
  String get policyFormUin => 'Plan UIN (optional)';

  @override
  String get policyFormUinHint =>
      'IRDAI plan id, e.g. 512N304V02 — on the schedule or brochure';

  @override
  String get motorChassis => 'Chassis no. (last 5)';

  @override
  String get motorEngine => 'Engine no. (last 5)';

  @override
  String motorChassisShort(String value) {
    return 'Chassis …$value';
  }

  @override
  String motorEngineShort(String value) {
    return 'Engine …$value';
  }

  @override
  String get motorFinancier => 'Loan with (bank / finance company)';

  @override
  String get motorFinancierHint => 'Leave empty if the vehicle has no loan';

  @override
  String motorFinancedBy(String name) {
    return 'Loan: $name';
  }

  @override
  String motorTaxLine(String base, String tax) {
    return 'Premium before tax $base + GST $tax';
  }

  @override
  String get healthTpa => 'Cashless help (TPA)';

  @override
  String get healthTpaHint => 'e.g. Medi Assist, or the insurer itself';

  @override
  String get healthTpaHelpline => '24x7 helpline';

  @override
  String healthCallHelpline(String number) {
    return 'Call helpline $number';
  }

  @override
  String get healthCardId => 'Health card / member ID (optional)';

  @override
  String healthCardShort(String id) {
    return 'Card $id';
  }

  @override
  String get vehicleCar => 'Car';

  @override
  String get vehicleTwoWheeler => 'Two-wheeler';

  @override
  String get vehicleGoods => 'Goods vehicle';

  @override
  String get vehiclePassenger => 'Taxi / bus';

  @override
  String get vehicleOther => 'Other';

  @override
  String get fuelPetrol => 'Petrol';

  @override
  String get fuelDiesel => 'Diesel';

  @override
  String get fuelCng => 'CNG';

  @override
  String get fuelElectric => 'Electric';

  @override
  String get fuelHybrid => 'Hybrid';

  @override
  String get motorVehicleTitle => 'Vehicle';

  @override
  String get motorRegistration => 'Registration number';

  @override
  String get motorRegistrationHint =>
      'e.g. PB 10 AB 1234 — empty if not registered yet';

  @override
  String get motorRegistrationInvalid =>
      'Check the number, e.g. PB10AB1234 or 22BH1234AA';

  @override
  String get motorNotRegistered => 'Not registered yet';

  @override
  String get motorVehicleType => 'Vehicle type';

  @override
  String get motorMakeModel => 'Make & model';

  @override
  String get motorMakeModelHint => 'e.g. Maruti Swift VXi';

  @override
  String get motorYear => 'Year of manufacture';

  @override
  String get motorYearInvalid => 'Enter a year like 2021';

  @override
  String get motorFuel => 'Fuel';

  @override
  String get motorPartsTitle => 'Cover parts';

  @override
  String get motorPartThirdParty => 'Third-party liability';

  @override
  String get motorPartThirdPartyHelp =>
      'Compulsory by law: injury or damage to others';

  @override
  String get motorPartOwnerPa => 'Owner-driver accident cover';

  @override
  String get motorPartOwnerPaHelp =>
      'Compulsory ₹15 lakh cover for the owner, unless exempt';

  @override
  String get motorPartOccupants => 'Passengers / pillion';

  @override
  String get motorPartOccupantsHelp =>
      'Optional: liability to people riding in the vehicle';

  @override
  String get motorPartOwnDamage => 'Own damage';

  @override
  String get motorPartOwnDamageHelp =>
      'Optional: the vehicle itself — accident, theft, fire, flood';

  @override
  String get motorOwnerPaExempt =>
      'Not needed: the owner already has ₹15 lakh+ accident cover, or it\'s a company vehicle';

  @override
  String get motorOwnerPaExemptShort => 'Not needed — owner has own cover';

  @override
  String get motorOwnerPaRequired =>
      'Owner-driver cover is compulsory with third-party. Switch it on, or tick why it isn\'t needed.';

  @override
  String get motorPartsRequired => 'Switch on at least one part';

  @override
  String get motorPartPremium => 'Premium for this part (₹, optional)';

  @override
  String get motorPartExpiry => 'Expiry date';

  @override
  String motorPartsTotal(String amount) {
    return 'Parts add up to $amount';
  }

  @override
  String get motorNotTaken => 'Not taken';

  @override
  String get motorIdv => 'IDV — insured value (₹, optional)';

  @override
  String get motorIdvShort => 'IDV';

  @override
  String get motorIdvHelp => 'From the policy schedule';

  @override
  String get motorNcb => 'No-claim bonus (NCB)';

  @override
  String motorNextNcb(int percent) {
    return 'Next year if no claim: $percent%';
  }

  @override
  String motorNcbProtected(int percent) {
    return 'Next year if no claim: $percent% (NCB protector keeps it after a claim)';
  }

  @override
  String get motorAddOns => 'Add-ons';

  @override
  String motorExpiresIn(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expires in $days days ($date)',
      one: 'Expires tomorrow ($date)',
      zero: 'Expires today ($date)',
    );
    return '$_temp0';
  }

  @override
  String motorExpired(String date) {
    return 'Expired on $date';
  }

  @override
  String motorNcbKeep(String date, int percent) {
    return 'Renew by $date to keep the $percent% NCB';
  }

  @override
  String get motorNcbLost => 'NCB lost — not renewed within 90 days of expiry';

  @override
  String get healthMembersTitle => 'Members covered';

  @override
  String healthMembersOnlyProposer(String name) {
    return 'Only $name is covered. For a family floater, add the others.';
  }

  @override
  String get healthAddMember => 'Add member';

  @override
  String healthAddFamily(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add whole family ($count)',
      one: 'Add 1 family member',
    );
    return '$_temp0';
  }

  @override
  String get healthAddMemberClient => 'Pick a client';

  @override
  String get healthAddMemberPerson => 'Type a person';

  @override
  String get healthAddMemberPersonHint =>
      'For someone who isn\'t your client, e.g. a parent';

  @override
  String get healthMemberTitle => 'Member';

  @override
  String get healthMemberRelation => 'Relation to proposer';

  @override
  String get healthMemberProposer => 'Proposer';

  @override
  String healthMemberAge(int age) {
    return 'Age $age';
  }

  @override
  String get healthMemberSumInsured =>
      'Own sum insured (₹, only if not shared)';

  @override
  String get healthMemberConditions => 'Pre-existing illnesses (optional)';

  @override
  String get healthMemberConditionsHint => 'e.g. Diabetes, BP';

  @override
  String healthMemberHas(String conditions) {
    return 'Has: $conditions';
  }

  @override
  String get healthBonus => 'No-claim bonus earned (₹, optional)';

  @override
  String get healthBonusHelp => 'Extra cover added for claim-free years';

  @override
  String get healthDeductible => 'Deductible (₹, optional)';

  @override
  String get healthPeriod => 'Policy period';

  @override
  String get healthWaitingTitle => 'Waiting periods & limits';

  @override
  String healthWaitingSummary(String initial, String ped, String specific) {
    return 'Usual values filled: $initial days first, $ped months for pre-existing illnesses, $specific months for named diseases.';
  }

  @override
  String get healthWaitingChange => 'Change / add porting & limits';

  @override
  String get healthCoveredSince => 'Continuously covered since';

  @override
  String get healthCoveredSinceHelp =>
      'Only if this policy was ported or continues an older one — waiting periods count from that first date. Leave empty for a new policy.';

  @override
  String get healthPreviousInsurer => 'Ported from (previous insurer)';

  @override
  String get healthInitialWaiting => 'First waiting (days)';

  @override
  String get healthPedWaiting => 'Pre-existing illness waiting (months)';

  @override
  String get healthSpecificWaiting => 'Named diseases waiting (months)';

  @override
  String healthWaitingMax(int max) {
    return 'IRDAI allows at most $max months';
  }

  @override
  String get healthNumberInvalid => 'Enter a whole number';

  @override
  String get healthCoPay => 'Co-pay';

  @override
  String get healthPercentInvalid => 'Enter 0 to 100';

  @override
  String get healthRoomRent => 'Room rent limit';

  @override
  String get healthRoomRentHint => 'e.g. Single private room';

  @override
  String get healthTotalCover => 'Health cover';

  @override
  String healthCoverBreakdown(String sumInsured, String bonus) {
    return '$sumInsured sum insured + $bonus bonus';
  }

  @override
  String get healthWaitingTimeline => 'Waiting periods';

  @override
  String get healthWaitingInitial => 'Illnesses covered';

  @override
  String get healthWaitingPed => 'Pre-existing illnesses covered';

  @override
  String get healthWaitingSpecific => 'Named diseases covered';

  @override
  String get healthWaitingMoratorium =>
      'Claim can\'t be refused for non-disclosure';

  @override
  String healthFrom(String date) {
    return 'From $date';
  }

  @override
  String healthSince(String date) {
    return 'Since $date ✓';
  }

  @override
  String healthWaitingNote(String date) {
    return 'Counted from $date. Accidents are covered from day one. Sum insured added later has its own waiting.';
  }

  @override
  String policyFormDuplicateNumber(String company) {
    return 'This policy number already exists for $company.';
  }

  @override
  String get clientPickerSearch => 'Search clients';

  @override
  String get clientPickerAddNew => 'Add new client';

  @override
  String policyFormMaturesOn(String date) {
    return 'Matures on $date';
  }

  @override
  String get policyFormBenefits => 'Survival benefits (money-back payouts)';

  @override
  String get policyFormAddBenefit => 'Add payout';

  @override
  String get benefitDate => 'Payout date';

  @override
  String get benefitAmount => 'Amount (₹)';

  @override
  String get policyFormNominees => 'Nominees';

  @override
  String get policyFormAddNominee => 'Add nominee';

  @override
  String get nomineeName => 'Nominee\'s name';

  @override
  String get nomineeFromFamilyTitle => 'Is the nominee one of the family?';

  @override
  String get nomineeSomeoneElse => 'Someone else';

  @override
  String nomineeAge(int age) {
    return '$age yrs';
  }

  @override
  String get personName => 'Name';

  @override
  String get personDob => 'Date of birth';

  @override
  String get nomineeRelation => 'Relation to insured (optional)';

  @override
  String get nomineeDob => 'Nominee\'s date of birth (optional)';

  @override
  String get nomineeShare => 'Share (%)';

  @override
  String get nomineeShareInvalid => 'Enter a share from 1 to 100';

  @override
  String get nomineeAppointee => 'Appointee\'s name (nominee is under 18)';

  @override
  String nomineeSharesInvalid(int total) {
    return 'Nominee shares add up to $total%. They must total 100%.';
  }

  @override
  String nomineeSummary(int share) {
    return '$share%';
  }

  @override
  String nomineeAppointeeSummary(String name) {
    return 'Appointee: $name';
  }

  @override
  String get policyFormRiders => 'Riders';

  @override
  String get policyFormAddRider => 'Add rider';

  @override
  String get riderName => 'Rider name';

  @override
  String get riderCover => 'Cover (₹, optional)';

  @override
  String get riderPremium => 'Premium (₹, optional)';

  @override
  String get policyFormStatus => 'Status';

  @override
  String get policyFormNote => 'Note (optional)';

  @override
  String get policyFormSource => 'Sold by';

  @override
  String get policyFormDelete => 'Delete policy';

  @override
  String get policyFormDeleteTitle => 'Delete this policy?';

  @override
  String policyFormDeleteMessage(String company, String number) {
    return '$company · $number will be removed.';
  }

  @override
  String get policyNotFound => 'This policy no longer exists.';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionRemove => 'Remove';

  @override
  String get sourceSheetTitle => 'Who sold this policy?';

  @override
  String get sourceSheetOnlineHint => 'PolicyBazaar, insurer\'s website…';

  @override
  String get sourceSheetAgentHint =>
      'Policy sold by another agent; you service it';

  @override
  String get sourcePlatform => 'Website / app (optional)';

  @override
  String get sourceAgentName => 'Agent\'s name';

  @override
  String get sourceAgentPhone => 'Agent\'s mobile (optional)';

  @override
  String get sourceAgentCode => 'Agent\'s code (optional)';

  @override
  String sourceOnlineWith(String platform) {
    return 'Online · $platform';
  }

  @override
  String sourceAgentLabel(String name) {
    return 'Agent: $name';
  }

  @override
  String get sourceUnknownCode => 'A deleted code';

  @override
  String get policyDetailsEdit => 'Edit policy';

  @override
  String get policyDetailsPeople => 'People';

  @override
  String get policyDetailsInsured => 'Insured';

  @override
  String get policyDetailsPremium => 'Premium';

  @override
  String get policyDetailsStart => 'Start date';

  @override
  String get policyDetailsTerm => 'Policy term';

  @override
  String get policyDetailsMaturityDate => 'Maturity date';

  @override
  String get policyDetailsMaturityGuaranteed => 'Maturity (guaranteed)';

  @override
  String get policyDetailsMaturityAt4 => 'Maturity at 4% (not guaranteed)';

  @override
  String get policyDetailsMaturityAt8 => 'Maturity at 8% (not guaranteed)';

  @override
  String get policyDetailsPension => 'Pension';

  @override
  String get policyDetailsPensionStart => 'Pension starts';

  @override
  String get policyDetailsBenefits => 'Benefits';

  @override
  String policyDetailsPayoutOn(String date) {
    return 'Payout on $date';
  }

  @override
  String get policyDetailsSumAssured => 'Sum assured';

  @override
  String get policyDetailsPlan => 'Plan';

  @override
  String get clientPoliciesTitle => 'Policies';

  @override
  String get clientPoliciesEmpty => 'No policies yet.';

  @override
  String get clientAddPolicy => 'Add policy';

  @override
  String get statusAuto => 'Auto (in force / grace / lapsed)';

  @override
  String get statusInGrace => 'In grace';

  @override
  String get policyFormPaidUpTo =>
      'Last premium paid — its due date (optional)';

  @override
  String get policyFormPaidUpToHelp =>
      'The due date of the most recent premium the client has paid. If they haven\'t paid the latest one, pick the one before. Leave empty if every premium so far is paid.';

  @override
  String policyFormNextDuePreview(String date) {
    return 'Next due will be $date';
  }

  @override
  String get policyFormNoMoreDues => 'All premiums are paid — nothing more due';

  @override
  String bannerNextDue(String date) {
    return 'Next premium due on $date';
  }

  @override
  String get bannerNothingDue => 'No premium due';

  @override
  String bannerInGrace(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days of grace left',
      one: '1 day of grace left',
      zero: 'last day of grace',
    );
    return 'Premium of $date unpaid · $_temp0';
  }

  @override
  String bannerLapsed(String date, String end) {
    return 'Premium of $date not paid; grace ended $end';
  }

  @override
  String get bannerMatured => 'This policy has matured';

  @override
  String get bannerClosed => 'Set by you; no premiums tracked';

  @override
  String get markPaid => 'Mark paid';

  @override
  String get remindWhatsApp => 'Remind';

  @override
  String get markPaidTitle => 'Premium paid';

  @override
  String markPaidFor(String date) {
    return 'For the premium due on $date';
  }

  @override
  String get markPaidOn => 'Paid on *';

  @override
  String get markPaidAmount => 'Amount (₹) *';

  @override
  String get markPaidMethod => 'How was it paid?';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodCheque => 'Cheque';

  @override
  String get methodOnline => 'Online / UPI';

  @override
  String get methodAutoDebit => 'Auto-debit';

  @override
  String get markPaidReceipt => 'Receipt number (optional)';

  @override
  String markPaidDone(String date) {
    return 'Premium recorded ✓  Next due $date';
  }

  @override
  String get markPaidDoneNoMore => 'Premium recorded ✓  All premiums paid!';

  @override
  String get paymentsTitle => 'Payments';

  @override
  String get paymentsEmpty => 'No payments recorded yet.';

  @override
  String paymentDetails(String due, String paid, String method) {
    return 'Due $due · paid $paid · $method';
  }

  @override
  String get paymentRemove => 'Remove this payment';

  @override
  String get paymentRemoveTitle => 'Remove this payment?';

  @override
  String paymentRemoveMessage(String date) {
    return 'The premium due on $date will show as unpaid again.';
  }

  @override
  String duesInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String duesGraceLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days of grace left',
      one: '1 day of grace left',
      zero: 'Last day of grace!',
    );
    return '$_temp0';
  }

  @override
  String duesWasDue(String date) {
    return 'Was due $date';
  }

  @override
  String get reminderLanguageTitle => 'Send the reminder in';

  @override
  String get reminderEnglish => 'English';

  @override
  String get reminderHindi => 'हिंदी (Hindi)';

  @override
  String reminderDueEn(
    String name,
    String company,
    String number,
    String amount,
    String date,
  ) {
    return 'Namaste $name ji, your $company policy $number premium of $amount is due on $date. Please pay on time to keep your policy active. Thank you.';
  }

  @override
  String reminderOverdueEn(
    String name,
    String company,
    String number,
    String amount,
    String date,
    String graceEnd,
  ) {
    return 'Namaste $name ji, your $company policy $number premium of $amount was due on $date. Please pay by $graceEnd (last day of the grace period) to keep your policy active. Thank you.';
  }

  @override
  String reminderLapsedEn(
    String name,
    String company,
    String number,
    String amount,
    String date,
  ) {
    return 'Namaste $name ji, your $company policy $number has lapsed because the premium of $amount due on $date was not paid. Please contact me to revive it. Thank you.';
  }

  @override
  String reminderDueHi(
    String name,
    String company,
    String number,
    String amount,
    String date,
  ) {
    return 'नमस्ते $name जी, आपकी $company पॉलिसी $number का $amount प्रीमियम $date को देय है। पॉलिसी चालू रखने के लिए कृपया समय पर भुगतान करें। धन्यवाद।';
  }

  @override
  String reminderOverdueHi(
    String name,
    String company,
    String number,
    String amount,
    String date,
    String graceEnd,
  ) {
    return 'नमस्ते $name जी, आपकी $company पॉलिसी $number का $amount प्रीमियम $date को देय था। पॉलिसी चालू रखने के लिए कृपया $graceEnd (ग्रेस अवधि का अंतिम दिन) तक भुगतान करें। धन्यवाद।';
  }

  @override
  String reminderLapsedHi(
    String name,
    String company,
    String number,
    String amount,
    String date,
  ) {
    return 'नमस्ते $name जी, $date को देय $amount प्रीमियम न भरने के कारण आपकी $company पॉलिसी $number लैप्स हो गई है। इसे फिर से चालू करने के लिए कृपया मुझसे संपर्क करें। धन्यवाद।';
  }

  @override
  String get moreMyCodes => 'My codes';

  @override
  String get moreMyCodesSubtitle =>
      'Agency, partner and POSP codes you sell under';

  @override
  String get demoTitle => 'Demo data (testing only)';

  @override
  String demoHelp(int clients, int policies) {
    return 'Fill the app with $clients made-up clients and $policies policies (LIC, HDFC Life, Niva Bupa, HDFC Ergo, Star Health, Acko, Tata AIG) to try every screen. They are marked DEMO.';
  }

  @override
  String get demoLoad => 'Load demo data';

  @override
  String get demoReload => 'Load demo data again';

  @override
  String get demoLoadTitle => 'Load demo data?';

  @override
  String get demoLoadMessage =>
      'Adds made-up codes, clients and policies marked DEMO, with dates around today so Dues has work in it. Their phone numbers are invented — don\'t send them WhatsApp reminders. You can remove them all later; your own records are never touched.';

  @override
  String get demoLoaded => 'Demo data loaded — open Home or Dues';

  @override
  String get demoRemove => 'Remove demo data';

  @override
  String get demoRemoveMessage =>
      'Delete every DEMO code, client and policy (and their payments)? Your own records stay.';

  @override
  String get demoRemoved => 'Demo data removed';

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
  String get codeFormShortName => 'Short name (optional)';

  @override
  String get codeFormShortNameHint =>
      'e.g. LIC main, Wife\'s HDFC — shown first everywhere';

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
      other: '$count policies are',
      one: '1 policy is',
    );
    return '$_temp0 sold under this code, so it can\'t be deleted.';
  }

  @override
  String get codeNotFound => 'This code no longer exists.';

  @override
  String codeLabelWithWhose(String whose, String company, String number) {
    return '$whose · $company · $number';
  }

  @override
  String codeDetails(String company, String type, String number) {
    return '$company · $type · $number';
  }

  @override
  String codeTitleNamed(String name, String title) {
    return '$name — $title';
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

  @override
  String get scanTitle => 'Scan policy document';

  @override
  String get scanIntro =>
      'Take a photo of each page of the policy, or choose the PDF the company sent. The details are read for you and the policy form opens filled in. You check everything before saving.';

  @override
  String get scanDocumentTitle => 'Document';

  @override
  String get scanTakePhoto => 'Take photo';

  @override
  String get scanAddPage => 'Add page';

  @override
  String get scanFromGallery => 'From gallery';

  @override
  String get scanChoosePdf => 'Choose PDF';

  @override
  String get scanPdfChosen => 'PDF chosen';

  @override
  String scanPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get scanOnlyPolicyDocs =>
      'Scan only policy papers (schedule, illustration, renewal notice). Don\'t scan Aadhaar, PAN, bank or medical papers.';

  @override
  String get scanConsent =>
      'The client agrees to this document being read by Claude, an AI service by Anthropic. BInOne deletes the copy there right after reading.';

  @override
  String get scanRead => 'Read document';

  @override
  String get scanReading =>
      'Reading the document… this usually takes 20 to 60 seconds.';

  @override
  String get scanFoundTitle => 'What was read';

  @override
  String get scanFactCompany => 'Company';

  @override
  String get scanFactPlan => 'Plan';

  @override
  String get scanFactNumber => 'Policy no.';

  @override
  String get scanFactProposer => 'Proposer';

  @override
  String get scanReaderNotes => 'Please double-check:';

  @override
  String get scanWhoseTitle => 'Whose policy is this?';

  @override
  String scanAddAsClient(String name) {
    return 'Add $name as a new client';
  }

  @override
  String get scanOtherClient => 'Choose another client';

  @override
  String get scanAgain => 'Scan another document';

  @override
  String get scanNothingTitle => 'Nothing could be read';

  @override
  String get scanNothingHelp =>
      'This doesn\'t look like an insurance document, or the pages weren\'t clear. Try the PDF from the company, or photos taken flat in good light.';

  @override
  String get scanProblemNotSetUp =>
      'Scanning isn\'t switched on in this version of the app yet.';

  @override
  String get scanProblemSignIn =>
      'Please sign out and sign in again, then try once more.';

  @override
  String get scanProblemTooLarge =>
      'This file is too big (over 30 MB). Try photos of the main pages instead.';

  @override
  String get scanProblemDailyLimit =>
      'Today\'s scan limit is used up. It starts again after midnight.';

  @override
  String get scanProblemNotReadable =>
      'The document couldn\'t be read. Try a clearer photo in good light, or the PDF.';

  @override
  String get scanProblemNoConnection =>
      'No internet connection, or the reply took too long. Please try again.';

  @override
  String get scanProblemFailed =>
      'Something went wrong while reading. Please try again in a minute.';

  @override
  String scanBannerTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filled from the scan: $count details read',
      one: 'Filled from the scan: 1 detail read',
    );
    return '$_temp0';
  }

  @override
  String get scanBannerCheck =>
      'Check every field against the document before saving — the reader can make mistakes.';

  @override
  String scanBannerMissing(String fields) {
    return 'Not found, please fill in: $fields';
  }

  @override
  String get scanGapCompany => 'company';

  @override
  String get scanGapNumber => 'policy number';

  @override
  String get scanGapStart => 'start date';

  @override
  String get scanGapPremium => 'premium';

  @override
  String scanNoteInsuredSkipped(String name) {
    return '$name\'s date of birth wasn\'t on the document, so they weren\'t added as the insured person.';
  }

  @override
  String scanNoteMemberSkipped(String name) {
    return '$name wasn\'t added as a member: no date of birth on the document.';
  }

  @override
  String get scanNoteSharesSplit =>
      'Nominee shares weren\'t printed, so they were split equally.';

  @override
  String get homeLists => 'Your lists';

  @override
  String get listsHelp => 'Tap a list to see only those policies.';

  @override
  String duesSummary(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count need attention',
      one: '1 needs attention',
    );
    return '$_temp0 · $amount to collect';
  }

  @override
  String get duesSummaryNone => 'Nothing due or in grace right now';

  @override
  String policiesHeaderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count policies',
      one: '1 policy',
    );
    return '$_temp0';
  }

  @override
  String get listInGrace => 'In grace';

  @override
  String get listInGraceHelp =>
      'Due date passed — can still be paid without a break';

  @override
  String get listInGraceEmpty => 'Nobody is in grace';

  @override
  String get listDueSoon => 'Due in 30 days';

  @override
  String get listDueSoonHelp => 'Premiums and renewals coming up';

  @override
  String get listDueSoonEmpty => 'Nothing due in the next 30 days';

  @override
  String get listLapsed => 'Lapsed';

  @override
  String get listLapsedHelp =>
      'Life policies not paid after grace — can usually be revived';

  @override
  String get listLapsedEmpty => 'No lapsed policies';

  @override
  String get listExpired => 'Expired';

  @override
  String get listExpiredHelp => 'Motor and health policies not renewed in time';

  @override
  String get listExpiredEmpty => 'No expired policies';

  @override
  String listExpiredOn(String date) {
    return 'Expired on $date';
  }

  @override
  String listNcbUntil(String date, int percent) {
    return 'renew by $date to keep $percent% NCB';
  }

  @override
  String get listFollowUpsHelp => 'People to call back';

  @override
  String followUpsOverdueCount(int count) {
    return '$count overdue';
  }

  @override
  String get followUpsOverdue => 'Overdue';

  @override
  String get followUpsLater => 'Coming up';

  @override
  String get followUpsEmptyTitle => 'No follow-ups';

  @override
  String get duesShareAll => 'Share all lists on WhatsApp';

  @override
  String get todayLapsesTonight => 'Lapses tonight if not paid';

  @override
  String get todayExpiresTonight => 'Expires tonight if not renewed';

  @override
  String get todayMaturity => 'Matures today';

  @override
  String get todaySurvivalBenefit => 'Money-back payout due today';

  @override
  String todayFamilyBirthday(int age, String holder) {
    return 'Birthday · turns $age · $holder\'s family';
  }

  @override
  String todayWedding(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
    );
    return 'Wedding anniversary · $_temp0';
  }

  @override
  String get statusExpired => 'Expired';

  @override
  String bannerExpired(String date) {
    return 'Not renewed in time (was due $date). Renew to restore cover.';
  }

  @override
  String reminderExpiredEn(
    String name,
    String company,
    String number,
    String date,
  ) {
    return 'Namaste $name ji, your $company policy $number was not renewed and has expired ($date). Please renew it as soon as possible so you stay covered — I can help. Thank you.';
  }

  @override
  String reminderExpiredHi(
    String name,
    String company,
    String number,
    String date,
  ) {
    return 'नमस्ते $name जी, आपकी $company पॉलिसी $number रिन्यू नहीं हुई और समाप्त हो गई है ($date)। कृपया जल्द से जल्द रिन्यू करवाएँ ताकि आपका कवर बना रहे — मैं मदद कर दूँगा। धन्यवाद।';
  }

  @override
  String greetFamilyBirthdayEn(String holder, String name) {
    return 'Dear $holder ji, wishing $name a very happy birthday! 🎂 May the year ahead bring good health and happiness to your family.';
  }

  @override
  String greetFamilyBirthdayHi(String holder, String name) {
    return 'प्रिय $holder जी, $name को जन्मदिन की हार्दिक शुभकामनाएँ! 🎂 आपके परिवार के लिए आने वाला साल स्वस्थ और खुशहाल हो।';
  }

  @override
  String greetWeddingEn(String name) {
    return 'Happy wedding anniversary, $name ji! 💐 Wishing you both many more years of love and happiness together.';
  }

  @override
  String greetWeddingHi(String name) {
    return 'शादी की सालगिरह की हार्दिक शुभकामनाएँ, $name जी! 💐 आप दोनों का साथ यूँ ही खुशियों से भरा रहे।';
  }

  @override
  String morningPayouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maturities or payouts',
      one: '1 maturity or payout',
    );
    return '$_temp0';
  }

  @override
  String get weddingAnniversary => 'Wedding anniversary';

  @override
  String get clientFormWedding => 'Wedding anniversary (optional)';

  @override
  String get clientFormWeddingPick => 'Pick the wedding date';

  @override
  String get clientFormWeddingInvalid =>
      'Enter a real date, not in the future (DD-MM-YYYY)';

  @override
  String clientDetailsMarried(String date, int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
    );
    return 'Married $date · $_temp0';
  }

  @override
  String get statusAutoHelp =>
      'Auto: the app works out In force, In grace, Lapsed or Expired from the payments you record. Paid-up, Surrendered and Claimed are decided by the company, so you set them here.';

  @override
  String get paidUpDialogTitle => 'Mark as paid-up';

  @override
  String get paidUpDialogHelp =>
      'Premiums have stopped and the cover continues at a reduced sum assured. The company\'s statement shows these dates.';

  @override
  String get paidUpLastPaid => 'Last premium paid (its due date)';

  @override
  String get paidUpFup => 'First unpaid premium (FUP) — optional';

  @override
  String paidUpFupIfUnknown(String date) {
    return 'If not known, leave empty: the app uses $date.';
  }

  @override
  String get paidUpDateInvalid =>
      'Enter a real date (DD-MM-YYYY), not in the future';

  @override
  String get paidUpFupBeforeLastPaid =>
      'The FUP comes after the last paid premium';

  @override
  String get paidUpConfirm => 'Mark paid-up';

  @override
  String get paidUpChangeDates => 'Change dates';

  @override
  String paidUpFupLabel(String date) {
    return 'First unpaid premium (FUP): $date';
  }

  @override
  String paidUpPremiumsPaid(int paid, int payable) {
    return 'Premiums paid: $paid of $payable';
  }

  @override
  String paidUpPremiumsPaidCount(int paid) {
    return 'Premiums paid: $paid';
  }

  @override
  String paidUpEstimate(String amount) {
    return 'Paid-up sum assured ≈ $amount plus bonus already earned (estimate — the company\'s statement decides)';
  }

  @override
  String paidUpMayHaveNoValue(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Only $years full years',
      one: 'Only 1 full year',
      zero: 'Not even 1 full year',
    );
    return '$_temp0 of premiums paid — many plans need 2–3 years before any paid-up value. Check with the company.';
  }

  @override
  String paidUpRevivable(String date) {
    return 'Can usually be revived (back to full cover) until $date';
  }

  @override
  String paidUpRevivalOver(String date) {
    return 'The usual revival period ended on $date';
  }

  @override
  String get bannerPaidUp =>
      'Premiums have stopped; the cover continues at a reduced sum assured.';

  @override
  String get moneyTitle => 'Money';

  @override
  String get moneyPaid => 'Paid so far';

  @override
  String get moneyToPay => 'Still to pay';

  @override
  String moneyAbout(String amount) {
    return 'about $amount';
  }

  @override
  String moneyPremiumsOf(int paid, int total) {
    return '$paid of $total premiums';
  }

  @override
  String moneyPremiumsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count premiums',
      one: '1 premium',
    );
    return '$_temp0';
  }

  @override
  String get moneyAllPaid => 'All paid ✓';

  @override
  String get moneyComingBack => 'Money coming back';

  @override
  String get moneyMaturity => 'Maturity';

  @override
  String get moneyMoneyBack => 'Money-back';

  @override
  String get moneyNext => 'next';

  @override
  String get moneyReceived => 'received';

  @override
  String get moneyTotal => 'Total coming back';

  @override
  String get moneyTotalAtLeast => 'Total coming back (at least)';

  @override
  String moneyPensionFrom(String date) {
    return 'from $date';
  }

  @override
  String get payoutsClientTitle => 'Payouts coming';

  @override
  String get payoutsFamilyTitle => 'Family payouts coming';

  @override
  String payoutsTotal(String amount) {
    return '$amount still to come';
  }

  @override
  String get listPayouts => 'Money-backs & maturities';

  @override
  String get listPayoutsHelp => 'Payouts to clients in the next 30 days';

  @override
  String get payoutsSoon => 'Next 30 days';

  @override
  String get payoutsThisYear => 'Later in the next 12 months';

  @override
  String get payoutsHelp =>
      'Money-backs and maturities coming to your clients. Call them before the money arrives.';

  @override
  String get payoutsEmptyTitle => 'No payouts in the next 12 months';

  @override
  String get payoutsTellClient => 'Tell the client on WhatsApp';

  @override
  String payoutMoneyBackEn(
    String name,
    String company,
    String number,
    String amount,
    String date,
  ) {
    return 'Namaste $name ji, good news! Your $company policy $number has a money-back of $amount due on $date. Please keep your bank details updated with the company. Call me for any help.';
  }

  @override
  String payoutMoneyBackHi(
    String name,
    String company,
    String number,
    String amount,
    String date,
  ) {
    return 'नमस्ते $name जी, खुशखबरी! आपकी $company पॉलिसी $number का $amount का मनी-बैक $date को मिलने वाला है। कृपया कंपनी के पास अपने बैंक विवरण अपडेट रखें। किसी भी मदद के लिए मुझे कॉल करें।';
  }

  @override
  String payoutMaturityEn(
    String name,
    String company,
    String number,
    String amount,
    String date,
  ) {
    return 'Namaste $name ji, good news! Your $company policy $number matures on $date — about $amount. Please keep your bank details updated with the company. Let\'s also talk about where to invest it.';
  }

  @override
  String payoutMaturityHi(
    String name,
    String company,
    String number,
    String amount,
    String date,
  ) {
    return 'नमस्ते $name जी, खुशखबरी! आपकी $company पॉलिसी $number $date को मैच्योर हो रही है — लगभग $amount। कृपया कंपनी के पास अपने बैंक विवरण अपडेट रखें। इसे कहाँ निवेश करें, इस पर भी बात कर लेते हैं।';
  }

  @override
  String get scanUpdateTitle => 'Update from document';

  @override
  String get scanUpdateIntro =>
      'Scan the benefit illustration or policy schedule of this policy. The app shows what it would add or change — you tick what to keep.';

  @override
  String get scanUpdateDocsHelp =>
      'Got the benefit illustration or schedule? Scan it to add the money-backs, maturity and plan details to this policy.';

  @override
  String get scanUpdateHelp =>
      'Tick what to save. Empty fields are ticked for you; changes to saved values are up to you.';

  @override
  String get scanUpdateNow => 'Now';

  @override
  String get scanUpdateDocument => 'Document';

  @override
  String get scanUpdateNothingSaved => '— (not saved yet)';

  @override
  String get scanUpdateGuaranteed => 'guaranteed';

  @override
  String get scanUpdateSumAssured => 'Sum assured';

  @override
  String get scanUpdatePremium => 'Premium';

  @override
  String get scanUpdatePpt => 'Premium paying term';

  @override
  String scanUpdateApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count changes',
      one: 'Save 1 change',
    );
    return '$_temp0';
  }

  @override
  String get scanUpdateSaved => 'Policy updated from the document';

  @override
  String get scanUpdateNothingTitle => 'Nothing new';

  @override
  String get scanUpdateNothingHelp =>
      'This document has nothing that isn\'t already saved on this policy.';

  @override
  String get scanNotePayoutsNoStart =>
      'Money-backs were listed by policy year, but the start date wasn\'t found — add them after filling in the start date.';

  @override
  String get reportsTitle => 'Reports (PDF)';

  @override
  String get reportsMoreSubtitle =>
      'Any client, family or list as a PDF to share or print';

  @override
  String get reportsHelp =>
      'Each report is made on this phone as a PDF. Share it on WhatsApp, save it, or print it from a PDF app.';

  @override
  String get reportsNameOnReports => 'Name on reports';

  @override
  String get reportsNameNotSet =>
      'Not set — reports show \"BInOne\" and your phone number';

  @override
  String get reportsNameHelp =>
      'Shown at the top of every report page, with your phone number.';

  @override
  String get reportsYourName => 'Your name';

  @override
  String get reportsFirm => 'Firm / agency name (optional)';

  @override
  String get reportsNameSaved => 'Saved';

  @override
  String get reportsForClient => 'For a client (to give them)';

  @override
  String get reportsOneClient => 'One client\'s policies';

  @override
  String get reportsOneClientHelp =>
      'Policies, cover, premiums, money-backs and nominees';

  @override
  String get reportsFamily => 'A whole family';

  @override
  String get reportsFamilyHelp =>
      'Every member\'s policies and the family\'s payouts';

  @override
  String get reportsNext12Months => 'Next 12 months';

  @override
  String get reportsNext5Years => 'Next 5 years';

  @override
  String get reportsAllComing => 'All still to come';

  @override
  String get reportsLists => 'Lists (for you)';

  @override
  String reportsPolicyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count policies',
      one: '1 policy',
      zero: 'No policies',
    );
    return '$_temp0';
  }

  @override
  String get reportsChoosePolicies => 'Policies by company, type or code';

  @override
  String get reportsChooseHelp =>
      'Tick what you want; nothing ticked means all.';

  @override
  String get reportsCompany => 'Company';

  @override
  String get reportsCode => 'Sold under code';

  @override
  String reportsMakePdf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Make PDF of $count policies',
      one: 'Make PDF of 1 policy',
      zero: 'No policies match',
    );
    return '$_temp0';
  }

  @override
  String get reportsAllPolicies => 'All policies';

  @override
  String get reportsClientPdf => 'Report (PDF)';

  @override
  String reportsJustClient(String name) {
    return 'Only $name';
  }

  @override
  String reportsWholeFamily(int count) {
    return 'Whole family ($count people)';
  }

  @override
  String get reportMaking => 'Making the PDF…';

  @override
  String get reportFailed => 'The PDF couldn\'t be made. Please try again.';

  @override
  String get reportSend => 'Send';

  @override
  String get reportSave => 'Save to phone';

  @override
  String get reportSaved => 'PDF saved';

  @override
  String get reportSaveFailed =>
      'The PDF couldn\'t be saved. Please try again.';

  @override
  String get reportGeneratedOn => 'Made with BInOne on';

  @override
  String reportPageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get reportCustomerNote =>
      'Prepared by your insurance advisor from the details on record. The insurance company\'s documents are final.';

  @override
  String get reportClientSubtitle => 'Your insurance policies';

  @override
  String reportFamilyTitle(String name) {
    return '$name family';
  }

  @override
  String reportFamilySubtitle(int count) {
    return '$count people · insurance policies';
  }

  @override
  String get reportPolicies => 'Policies';

  @override
  String get reportClients => 'Clients';

  @override
  String get reportLifeCover => 'Life cover';

  @override
  String get reportHealthCover => 'Health cover';

  @override
  String get reportVehicles => 'Vehicles insured';

  @override
  String get reportYearlyPremium => 'Premium per year';

  @override
  String get reportPaidSoFar => 'Premiums paid so far (about)';

  @override
  String get reportMoneyToCome => 'Money still to come';

  @override
  String get reportPoliciesTitle => 'Policies';

  @override
  String get reportPayoutsTitle => 'Money-backs & maturity';

  @override
  String get reportNomineesTitle => 'Nominees';

  @override
  String get reportMember => 'Name';

  @override
  String get reportClient => 'Client';

  @override
  String get reportPhone => 'Phone';

  @override
  String get reportPolicy => 'Policy';

  @override
  String get reportType => 'Type';

  @override
  String get reportStart => 'Start';

  @override
  String get reportPremium => 'Premium';

  @override
  String get reportCover => 'Cover';

  @override
  String get reportStatus => 'Status';

  @override
  String get reportDate => 'Date';

  @override
  String get reportWhat => 'What';

  @override
  String get reportAmount => 'Amount';

  @override
  String get reportNominee => 'Nominee';

  @override
  String get reportRelation => 'Relation';

  @override
  String get reportShare => 'Share';

  @override
  String get reportStillToCome => 'Still to come';

  @override
  String reportNextDue(String date) {
    return 'next due $date';
  }

  @override
  String get reportNoPolicies => 'No policies.';

  @override
  String reportPeriod(String from, String to) {
    return '$from to $to';
  }

  @override
  String get reportPayoutsCount => 'Payouts';

  @override
  String get reportTotal => 'Total';

  @override
  String get reportByYear => 'By year';

  @override
  String get reportYear => 'Year';

  @override
  String reportAsOn(String date) {
    return 'As on $date';
  }

  @override
  String get reportPremiumTotal => 'Premiums';

  @override
  String get reportDueDate => 'Due date';

  @override
  String get reportNothingInList => 'Nothing in this list right now.';

  @override
  String get reportPaidUpTitle => 'Paid-up policies';

  @override
  String get reportFup => 'FUP';

  @override
  String get reportPaidUpCover => 'Paid-up cover';

  @override
  String get reportRevivableUntil => 'Revive by';

  @override
  String get loginGoogle => 'Continue with Google';

  @override
  String get loginOrPhone => 'or use your mobile number';

  @override
  String get loginGoogleNotSetUp =>
      'Google sign-in isn\'t switched on for this app yet. Please try the mobile number, or ask for help.';

  @override
  String get accountGoogle => 'Signed in with Google';

  @override
  String get accountSignedInPhone => 'Signed in with your mobile number';

  @override
  String get lockTitle => 'BInOne is locked';

  @override
  String get lockHelp =>
      'Use your fingerprint or your phone\'s screen lock to open it.';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockReason => 'Unlock BInOne';

  @override
  String get lockConfirmReason => 'Confirm it\'s you';

  @override
  String get lockSetting => 'App lock';

  @override
  String get lockSettingHelp => 'Fingerprint or phone PIN when BInOne opens';

  @override
  String get lockNotAvailable =>
      'Set a screen lock or fingerprint in your phone\'s settings first.';

  @override
  String get lockTurnedOn => 'App lock is on';

  @override
  String get lockTurnedOff => 'App lock is off';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String privacyUpdated(String date) {
    return 'Last updated $date';
  }

  @override
  String get privacyWhoTitle => 'Who this is for';

  @override
  String get privacyWho =>
      'BInOne helps insurance agents keep their clients\' policies in one place. You, the agent, decide what to record about your clients; BInOne stores it for you and shows it only to you.';

  @override
  String get privacyWhatTitle => 'What is stored';

  @override
  String get privacyWhat =>
      'Your sign-in (Google account email or mobile number); the clients, families, policies, payments, claims and follow-ups you add; your name for reports. PAN and Aadhaar are optional, saved only with the client\'s consent, and shown masked. Health details you note are visible only to you.';

  @override
  String get privacyWhereTitle => 'Where it is kept';

  @override
  String get privacyWhere =>
      'In Google Firebase (Cloud Firestore, Mumbai region), protected in transit and at rest. Security rules let only your account read or change your records — no other agent can see them. App lock (fingerprint or phone PIN) protects the app on your phone.';

  @override
  String get privacyScanTitle => 'Scanned documents';

  @override
  String get privacyScan =>
      'When you scan a policy document, it is sent securely to Anthropic\'s Claude AI to read the details, only after you confirm the client agrees. BInOne deletes the copy there right after reading and keeps none itself. Anthropic may keep request data for a limited time for safety checks under its own terms.';

  @override
  String get privacyCrashTitle => 'Crash reports';

  @override
  String get privacyCrash =>
      'If the app breaks, a crash report (the error and where in the app it happened) goes to Firebase Crashlytics so it can be fixed. It contains no client data.';

  @override
  String get privacyNeverTitle => 'What we never do';

  @override
  String get privacyNever =>
      'No ads. Your data is not sold or shared with insurance companies, other agents or anyone else. BInOne never asks for or stores your passwords for insurer portals.';

  @override
  String get privacyConsentTitle => 'Your clients\' consent';

  @override
  String get privacyConsent =>
      'Add a client only with their consent (the app records when). Under India\'s Digital Personal Data Protection Act 2023, they can ask you to correct or delete their details, and you can do so in the app.';

  @override
  String get privacyRightsTitle => 'Your rights';

  @override
  String get privacyRights =>
      'Get a copy of everything: More → Export my data. Correct anything by editing it. Delete everything, including your account: More → Delete my account and data.';

  @override
  String get privacyContactTitle => 'Contact';

  @override
  String privacyContact(String email) {
    return 'Questions or data requests: $email';
  }

  @override
  String get deleteAccount => 'Delete my account and data';

  @override
  String get deleteAccountHelp => 'Removes everything you saved, for good';

  @override
  String get deleteAccountTitle => 'Delete everything?';

  @override
  String get deleteAccountMessage =>
      'This permanently deletes your account and every client, policy, payment, claim and follow-up you saved. It cannot be undone.\n\nTip: first save a copy with More → Export my data.';

  @override
  String get deleteWord => 'DELETE';

  @override
  String deleteTypeWord(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get deleteSignInAgainTitle => 'Please sign in again first';

  @override
  String get deleteSignInAgain =>
      'For your safety, deleting needs a fresh sign-in. Sign out, sign in again, and then delete within a few minutes.';

  @override
  String get deleteFailed =>
      'Couldn\'t delete everything. Check the internet connection and try again.';

  @override
  String get privacyAccessTitle => 'Who can see your data';

  @override
  String get privacyAccess =>
      'Other agents never can — the database\'s security rules stop them. The people who run BInOne can technically reach the database to keep it working, as with any app; they look at your records only when you ask for help, and their accounts are protected with 2-step verification.';

  @override
  String get scanProblemNotAllowed =>
      'Scanning isn\'t switched on for your account yet. Ask BInOne support to add you.';

  @override
  String get privacyPurposeTitle => 'Why it is used';

  @override
  String get privacyPurpose =>
      'Only to run BInOne for you: show your clients and policies, work out dues and reminders, make your reports, and read documents you choose to scan. Never for advertising, profiling or selling.';

  @override
  String get privacySharingTitle => 'Service providers we use';

  @override
  String get privacySharing =>
      'Google (Firebase): sign-in, the database (Mumbai, India) and crash reports. Cloudflare: runs the small server that passes scanned documents on; it stores nothing. Anthropic (USA): its Claude AI reads documents you scan. Each is bound by its own terms to protect the data. Some of this happens outside India, which India\'s data protection law allows unless the Government restricts a country.';

  @override
  String get privacyRetentionTitle => 'How long it is kept';

  @override
  String get privacyRetention =>
      'Your records stay as long as your account exists. When you delete your account, they are removed from the database at once; Google clears its own copies within its standard deletion time. Scanned documents are deleted right after reading (at most one hour). Crash reports are kept for up to 90 days.';

  @override
  String get privacySecurityTitle => 'How it is protected';

  @override
  String get privacySecurity =>
      'Everything travels encrypted (HTTPS) and is stored encrypted by Google. Security rules let each agent reach only their own records. App lock adds your fingerprint or phone PIN. No system is perfectly secure; if a breach ever affected your data, we would tell you and the authorities as the law requires.';

  @override
  String get privacyChildrenTitle => 'Children';

  @override
  String get privacyChildren =>
      'BInOne is for insurance professionals aged 18 or over. Agents may record a client\'s children (for example as insured persons or nominees) only with a parent\'s or guardian\'s consent.';

  @override
  String get privacyGrievanceTitle => 'Questions and complaints';

  @override
  String privacyGrievance(String email) {
    return 'To ask a question, correct something, or complain about how your data is handled, write to $email. We reply as soon as possible and within the time the law sets. If you are not satisfied, you can approach the Data Protection Board of India.';
  }

  @override
  String get privacyGrievanceNoEmail =>
      'To ask a question, correct something, or complain about how your data is handled, contact the person who gave you BInOne. If you are not satisfied, you can approach the Data Protection Board of India.';

  @override
  String get privacyChangesTitle => 'Changes to this policy';

  @override
  String get privacyChanges =>
      'If this policy changes, the new version appears here with a new date. Big changes will also be shown when you open the app.';

  @override
  String get waitingTitle => 'Almost there';

  @override
  String get waitingHelp =>
      'BInOne is invite-only for now. Ask to join and you\'ll get in as soon as you\'re approved — this screen opens the app by itself.';

  @override
  String get waitingSentTitle => 'Request sent';

  @override
  String get waitingSentHelp =>
      'You\'ll get in as soon as you\'re approved. Keep this screen open or come back later.';

  @override
  String waitingSignedInAs(String who) {
    return 'Signed in as $who';
  }

  @override
  String get waitingName => 'Your name (so they know who you are)';

  @override
  String get waitingRequest => 'Ask to join';

  @override
  String get approveTitle => 'Approve agents';

  @override
  String get approveMoreSubtitle => 'Who may use BInOne';

  @override
  String get approveHelp =>
      'BInOne is invite-only. Approve people who asked to join, or add someone by the Gmail address or mobile number they sign in with. Approved people can also scan documents.';

  @override
  String approveWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waiting · $count',
      zero: 'Waiting',
    );
    return '$_temp0';
  }

  @override
  String get approveNobodyWaiting => 'Nobody is waiting.';

  @override
  String get approveApprove => 'Approve';

  @override
  String get approveDecline => 'Decline';

  @override
  String get approveDone => 'Approved';

  @override
  String get approveDeclined => 'Declined';

  @override
  String get approveAddTitle => 'Add someone';

  @override
  String get approveAddLabel => 'Gmail address or mobile number';

  @override
  String get approveInvalid =>
      'Enter a Gmail address or a 10-digit mobile number';

  @override
  String approveApproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Approved · $count',
      zero: 'Approved',
    );
    return '$_temp0';
  }

  @override
  String get approveRemoveTitle => 'Remove access?';

  @override
  String approveRemoveMessage(String who) {
    return '$who won\'t be able to open BInOne any more. Their saved data stays, and comes back if you approve them again.';
  }

  @override
  String get approveRemoved => 'Access removed';
}
