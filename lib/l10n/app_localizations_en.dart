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
  String get dashboardGreetingMorning => 'Good morning 👋';

  @override
  String get dashboardGreetingAfternoon => 'Good afternoon 👋';

  @override
  String get dashboardGreetingEvening => 'Good evening 👋';

  @override
  String dashboardToCollect(String amount) {
    return '$amount to collect in the next 30 days';
  }

  @override
  String get dashboardAllCollected => 'Nothing to collect in the next 30 days';

  @override
  String get dashboardTileClients => 'Clients';

  @override
  String get dashboardTilePolicies => 'Policies';

  @override
  String get dashboardTileDue => 'Due in 30 days';

  @override
  String get dashboardTileLapsed => 'Lapsed';

  @override
  String get dashboardComingUp => 'Coming up';

  @override
  String get dashboardSeeAll => 'See all';

  @override
  String get dashboardNothingDue => 'No premiums due in the next 30 days 🎉';

  @override
  String get dashboardBook => 'Your policies';

  @override
  String get dashboardBookEmpty =>
      'Add a policy to see your mix of Life, Health and Motor.';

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
  String get policyDetailsProposer => 'Proposer';

  @override
  String get policyDetailsInsured => 'Insured';

  @override
  String get policyDetailsPremium => 'Premium';

  @override
  String get policyDetailsPayment => 'Payment';

  @override
  String get policyDetailsStart => 'Start date';

  @override
  String get policyDetailsTerm => 'Policy term';

  @override
  String get policyDetailsPpt => 'Pays premiums for';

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
  String get policyDetailsKind => 'Plan kind';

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
  String get policyFormPaidUpTo => 'Premiums paid up to (optional)';

  @override
  String get policyFormPaidUpToHint => 'Empty = paid every premium so far';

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
  String get duesOverdue => 'Overdue · in grace';

  @override
  String get duesToday => 'Due today';

  @override
  String get duesThisWeek => 'This week';

  @override
  String get duesThisMonth => 'This month';

  @override
  String get duesLapsed => 'Lapsed · needs revival';

  @override
  String get duesToCollect => 'To collect in the next 30 days';

  @override
  String get duesAllClearTitle => 'All clear! 🎉';

  @override
  String get duesAllClearMessage => 'No premiums are due in the next 30 days.';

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
