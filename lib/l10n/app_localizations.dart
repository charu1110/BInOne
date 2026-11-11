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

  /// No description provided for @dashboardGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning 👋'**
  String get dashboardGreetingMorning;

  /// No description provided for @dashboardGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon 👋'**
  String get dashboardGreetingAfternoon;

  /// No description provided for @dashboardGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening 👋'**
  String get dashboardGreetingEvening;

  /// No description provided for @dashboardToCollect.
  ///
  /// In en, this message translates to:
  /// **'{amount} to collect in the next 30 days'**
  String dashboardToCollect(String amount);

  /// No description provided for @dashboardAllCollected.
  ///
  /// In en, this message translates to:
  /// **'Nothing to collect in the next 30 days'**
  String get dashboardAllCollected;

  /// No description provided for @dashboardTileClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get dashboardTileClients;

  /// No description provided for @dashboardTilePolicies.
  ///
  /// In en, this message translates to:
  /// **'Policies'**
  String get dashboardTilePolicies;

  /// No description provided for @dashboardTileDue.
  ///
  /// In en, this message translates to:
  /// **'Due in 30 days'**
  String get dashboardTileDue;

  /// No description provided for @dashboardTileLapsed.
  ///
  /// In en, this message translates to:
  /// **'Lapsed'**
  String get dashboardTileLapsed;

  /// No description provided for @dashboardComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get dashboardComingUp;

  /// No description provided for @dashboardSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get dashboardSeeAll;

  /// No description provided for @dashboardNothingDue.
  ///
  /// In en, this message translates to:
  /// **'No premiums due in the next 30 days 🎉'**
  String get dashboardNothingDue;

  /// No description provided for @dashboardBook.
  ///
  /// In en, this message translates to:
  /// **'Your policies'**
  String get dashboardBook;

  /// No description provided for @dashboardBookEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a policy to see your mix of Life, Health and Motor.'**
  String get dashboardBookEmpty;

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

  /// No description provided for @clientsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get clientsAdd;

  /// No description provided for @savedClient.
  ///
  /// In en, this message translates to:
  /// **'Client saved'**
  String get savedClient;

  /// No description provided for @savedClientNew.
  ///
  /// In en, this message translates to:
  /// **'{name} added to your clients'**
  String savedClientNew(String name);

  /// No description provided for @savedPolicy.
  ///
  /// In en, this message translates to:
  /// **'Policy saved'**
  String get savedPolicy;

  /// No description provided for @savedPolicyNew.
  ///
  /// In en, this message translates to:
  /// **'Policy added. Dues and reminders are on.'**
  String get savedPolicyNew;

  /// No description provided for @savedCode.
  ///
  /// In en, this message translates to:
  /// **'Code saved'**
  String get savedCode;

  /// No description provided for @clientsPolicyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No policies} =1{1 policy} other{{count} policies}}'**
  String clientsPolicyCount(int count);

  /// No description provided for @listShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}'**
  String listShowing(int shown, int total);

  /// No description provided for @clientsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name or mobile'**
  String get clientsSearch;

  /// No description provided for @clientsAllCodes.
  ///
  /// In en, this message translates to:
  /// **'All sources'**
  String get clientsAllCodes;

  /// No description provided for @clientsAllClasses.
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get clientsAllClasses;

  /// No description provided for @clientClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Class {name}'**
  String clientClassLabel(String name);

  /// No description provided for @clientsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No clients match your search.'**
  String get clientsNoMatch;

  /// No description provided for @sourceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get sourceOnline;

  /// No description provided for @sourceOtherAgent.
  ///
  /// In en, this message translates to:
  /// **'Another agent'**
  String get sourceOtherAgent;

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

  /// No description provided for @clientFormGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get clientFormGender;

  /// No description provided for @clientFormGenderRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a gender'**
  String get clientFormGenderRequired;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @clientFormClass.
  ///
  /// In en, this message translates to:
  /// **'Client class (optional)'**
  String get clientFormClass;

  /// No description provided for @clientFormRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks (only you can see these)'**
  String get clientFormRemarks;

  /// No description provided for @clientFormRemarksHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Prefers calls after 6 pm; planning child\'s education policy'**
  String get clientFormRemarksHint;

  /// No description provided for @clientFormFatherName.
  ///
  /// In en, this message translates to:
  /// **'Father\'s name'**
  String get clientFormFatherName;

  /// No description provided for @clientFormMotherName.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s name'**
  String get clientFormMotherName;

  /// No description provided for @clientFormSpouseName.
  ///
  /// In en, this message translates to:
  /// **'Husband/Wife\'s name'**
  String get clientFormSpouseName;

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

  /// No description provided for @clientFormDeleteHasPolicies.
  ///
  /// In en, this message translates to:
  /// **'{name} has policies. Delete those policies before deleting the client.'**
  String clientFormDeleteHasPolicies(String name);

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

  /// No description provided for @clientFormBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic details'**
  String get clientFormBasic;

  /// No description provided for @clientFormRanking.
  ///
  /// In en, this message translates to:
  /// **'Class & your note'**
  String get clientFormRanking;

  /// No description provided for @clientDetailsRelatives.
  ///
  /// In en, this message translates to:
  /// **'Parents & spouse'**
  String get clientDetailsRelatives;

  /// No description provided for @clientDetailsContact.
  ///
  /// In en, this message translates to:
  /// **'Contact & address'**
  String get clientDetailsContact;

  /// No description provided for @clientDetailsWork.
  ///
  /// In en, this message translates to:
  /// **'Work & income'**
  String get clientDetailsWork;

  /// No description provided for @clientDetailsIds.
  ///
  /// In en, this message translates to:
  /// **'ID documents'**
  String get clientDetailsIds;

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
  /// **'Open a client and tap \"Add policy\". Policies from every company will appear here in one list.'**
  String get policiesEmptyMessage;

  /// No description provided for @policiesGoToClients.
  ///
  /// In en, this message translates to:
  /// **'Go to clients'**
  String get policiesGoToClients;

  /// No description provided for @policiesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search policy no., client or company'**
  String get policiesSearch;

  /// No description provided for @policiesAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get policiesAllTypes;

  /// No description provided for @policiesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No policies match your search.'**
  String get policiesNoMatch;

  /// No description provided for @policyTileTitle.
  ///
  /// In en, this message translates to:
  /// **'{company} · {number}'**
  String policyTileTitle(String company, String number);

  /// No description provided for @policyNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due {date}'**
  String policyNextDue(String date);

  /// No description provided for @policyPremiumEvery.
  ///
  /// In en, this message translates to:
  /// **'{amount} {mode}'**
  String policyPremiumEvery(String amount, String mode);

  /// No description provided for @policyYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String policyYears(int count);

  /// No description provided for @policyTypeLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get policyTypeLife;

  /// No description provided for @policyTypeHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get policyTypeHealth;

  /// No description provided for @policyTypeMotor.
  ///
  /// In en, this message translates to:
  /// **'Motor'**
  String get policyTypeMotor;

  /// No description provided for @policyTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get policyTypeOther;

  /// No description provided for @payTypeRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular pay'**
  String get payTypeRegular;

  /// No description provided for @payTypeLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited pay'**
  String get payTypeLimited;

  /// No description provided for @payTypeSingle.
  ///
  /// In en, this message translates to:
  /// **'Single pay'**
  String get payTypeSingle;

  /// No description provided for @modeYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get modeYearly;

  /// No description provided for @modeHalfYearly.
  ///
  /// In en, this message translates to:
  /// **'Half-yearly'**
  String get modeHalfYearly;

  /// No description provided for @modeQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get modeQuarterly;

  /// No description provided for @modeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get modeMonthly;

  /// No description provided for @statusInForce.
  ///
  /// In en, this message translates to:
  /// **'In force'**
  String get statusInForce;

  /// No description provided for @statusLapsed.
  ///
  /// In en, this message translates to:
  /// **'Lapsed'**
  String get statusLapsed;

  /// No description provided for @statusPaidUp.
  ///
  /// In en, this message translates to:
  /// **'Paid-up'**
  String get statusPaidUp;

  /// No description provided for @statusMatured.
  ///
  /// In en, this message translates to:
  /// **'Matured'**
  String get statusMatured;

  /// No description provided for @statusSurrendered.
  ///
  /// In en, this message translates to:
  /// **'Surrendered'**
  String get statusSurrendered;

  /// No description provided for @statusClaimed.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get statusClaimed;

  /// No description provided for @policyFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add policy'**
  String get policyFormAddTitle;

  /// No description provided for @policyFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit policy'**
  String get policyFormEditTitle;

  /// No description provided for @policyFormProposer.
  ///
  /// In en, this message translates to:
  /// **'Proposer (pays the premium): {name}'**
  String policyFormProposer(String name);

  /// No description provided for @policyFormNumber.
  ///
  /// In en, this message translates to:
  /// **'Policy number *'**
  String get policyFormNumber;

  /// No description provided for @policyFormPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan name / number (optional)'**
  String get policyFormPlan;

  /// No description provided for @policyFormType.
  ///
  /// In en, this message translates to:
  /// **'Policy type'**
  String get policyFormType;

  /// No description provided for @policyFormInsured.
  ///
  /// In en, this message translates to:
  /// **'Insured person'**
  String get policyFormInsured;

  /// No description provided for @policyFormInsuredSame.
  ///
  /// In en, this message translates to:
  /// **'Same as proposer'**
  String get policyFormInsuredSame;

  /// No description provided for @policyFormInsuredOther.
  ///
  /// In en, this message translates to:
  /// **'Someone else'**
  String get policyFormInsuredOther;

  /// No description provided for @policyFormInsuredPick.
  ///
  /// In en, this message translates to:
  /// **'Insured person *'**
  String get policyFormInsuredPick;

  /// No description provided for @policyFormStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date (DOC) *'**
  String get policyFormStartDate;

  /// No description provided for @policyFormSumAssured.
  ///
  /// In en, this message translates to:
  /// **'Sum assured (₹, optional)'**
  String get policyFormSumAssured;

  /// No description provided for @policyFormSumInsured.
  ///
  /// In en, this message translates to:
  /// **'Sum insured (₹, optional)'**
  String get policyFormSumInsured;

  /// No description provided for @policyFormCurrentValues.
  ///
  /// In en, this message translates to:
  /// **'Current values (from statement)'**
  String get policyFormCurrentValues;

  /// No description provided for @policyFormBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus accrued (₹)'**
  String get policyFormBonus;

  /// No description provided for @policyFormLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan taken (₹)'**
  String get policyFormLoan;

  /// No description provided for @policyFormSurrenderValue.
  ///
  /// In en, this message translates to:
  /// **'Surrender value (₹)'**
  String get policyFormSurrenderValue;

  /// No description provided for @payoutPatternButton.
  ///
  /// In en, this message translates to:
  /// **'Fill by pattern'**
  String get payoutPatternButton;

  /// No description provided for @payoutPatternTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill payouts by pattern'**
  String get payoutPatternTitle;

  /// No description provided for @payoutPatternHelp.
  ///
  /// In en, this message translates to:
  /// **'For example: after 5 years, then every 5 years, 15% of sum assured. You can still edit each payout afterwards.'**
  String get payoutPatternHelp;

  /// No description provided for @payoutPatternFirst.
  ///
  /// In en, this message translates to:
  /// **'First payout after (years)'**
  String get payoutPatternFirst;

  /// No description provided for @payoutPatternEvery.
  ///
  /// In en, this message translates to:
  /// **'Then every (years)'**
  String get payoutPatternEvery;

  /// No description provided for @payoutPatternPercent.
  ///
  /// In en, this message translates to:
  /// **'% of sum assured each time'**
  String get payoutPatternPercent;

  /// No description provided for @payoutPatternNeeds.
  ///
  /// In en, this message translates to:
  /// **'Enter the start date, policy term and sum assured first.'**
  String get payoutPatternNeeds;

  /// No description provided for @policyDetailsSumInsured.
  ///
  /// In en, this message translates to:
  /// **'Sum insured'**
  String get policyDetailsSumInsured;

  /// No description provided for @policyDetailsValuesAsOn.
  ///
  /// In en, this message translates to:
  /// **'Values as on'**
  String get policyDetailsValuesAsOn;

  /// No description provided for @policyFormPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium per instalment (₹) *'**
  String get policyFormPremium;

  /// No description provided for @policyFormPremiumSingle.
  ///
  /// In en, this message translates to:
  /// **'Single premium (₹) *'**
  String get policyFormPremiumSingle;

  /// No description provided for @policyFormAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 25000 or 4962.50'**
  String get policyFormAmountInvalid;

  /// No description provided for @policyFormPayType.
  ///
  /// In en, this message translates to:
  /// **'Premium payment'**
  String get policyFormPayType;

  /// No description provided for @policyFormMode.
  ///
  /// In en, this message translates to:
  /// **'Pays every'**
  String get policyFormMode;

  /// No description provided for @policyFormModeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose how often premiums are paid'**
  String get policyFormModeRequired;

  /// No description provided for @policyFormPpt.
  ///
  /// In en, this message translates to:
  /// **'Premium paying term (years) *'**
  String get policyFormPpt;

  /// No description provided for @policyFormTerm.
  ///
  /// In en, this message translates to:
  /// **'Policy term (years)'**
  String get policyFormTerm;

  /// No description provided for @policyFormYearsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter years from 1 to 100'**
  String get policyFormYearsInvalid;

  /// No description provided for @policyFormPptTooLong.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be longer than the policy term'**
  String get policyFormPptTooLong;

  /// No description provided for @policyFormMaturityType.
  ///
  /// In en, this message translates to:
  /// **'Maturity amount'**
  String get policyFormMaturityType;

  /// No description provided for @maturityGuaranteed.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed'**
  String get maturityGuaranteed;

  /// No description provided for @maturityNonGuaranteed.
  ///
  /// In en, this message translates to:
  /// **'Non-guaranteed'**
  String get maturityNonGuaranteed;

  /// No description provided for @policyFormMaturityGuaranteed.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed maturity amount (₹, optional)'**
  String get policyFormMaturityGuaranteed;

  /// No description provided for @policyFormMaturityAt4.
  ///
  /// In en, this message translates to:
  /// **'At 4% a year (₹, from the illustration)'**
  String get policyFormMaturityAt4;

  /// No description provided for @policyFormMaturityAt8.
  ///
  /// In en, this message translates to:
  /// **'At 8% a year (₹, from the illustration)'**
  String get policyFormMaturityAt8;

  /// No description provided for @policyFormPensionAmount.
  ///
  /// In en, this message translates to:
  /// **'Pension amount (₹, optional)'**
  String get policyFormPensionAmount;

  /// No description provided for @policyFormPensionFrequency.
  ///
  /// In en, this message translates to:
  /// **'Pension paid every'**
  String get policyFormPensionFrequency;

  /// No description provided for @policyFormPensionStart.
  ///
  /// In en, this message translates to:
  /// **'Pension starts on (optional)'**
  String get policyFormPensionStart;

  /// No description provided for @policyFormCompany.
  ///
  /// In en, this message translates to:
  /// **'Company *'**
  String get policyFormCompany;

  /// No description provided for @policyFormKind.
  ///
  /// In en, this message translates to:
  /// **'Plan kind *'**
  String get policyFormKind;

  /// No description provided for @policyFormKindRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the plan kind'**
  String get policyFormKindRequired;

  /// No description provided for @policyFormKindSearch.
  ///
  /// In en, this message translates to:
  /// **'Search or type a plan kind'**
  String get policyFormKindSearch;

  /// No description provided for @policyFormProposerLabel.
  ///
  /// In en, this message translates to:
  /// **'Proposer (pays the premium) *'**
  String get policyFormProposerLabel;

  /// No description provided for @policyFormChooseClient.
  ///
  /// In en, this message translates to:
  /// **'Choose a client'**
  String get policyFormChooseClient;

  /// No description provided for @policyFormRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'Fields marked * are required.'**
  String get policyFormRequiredHint;

  /// No description provided for @policyFormSectionPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get policyFormSectionPeople;

  /// No description provided for @policyFormSectionPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get policyFormSectionPlan;

  /// No description provided for @policyFormSectionPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get policyFormSectionPremium;

  /// No description provided for @policyFormSectionCover.
  ///
  /// In en, this message translates to:
  /// **'Cover & maturity'**
  String get policyFormSectionCover;

  /// No description provided for @policyFormSectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Status & notes'**
  String get policyFormSectionStatus;

  /// No description provided for @occasionsTitle.
  ///
  /// In en, this message translates to:
  /// **'This week: birthdays & anniversaries'**
  String get occasionsTitle;

  /// No description provided for @occasionBirthday.
  ///
  /// In en, this message translates to:
  /// **'{name} turns {age}'**
  String occasionBirthday(String name, int age);

  /// No description provided for @occasionAnniversary.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s policy: {years, plural, =1{1 year} other{{years} years}}'**
  String occasionAnniversary(String name, int years);

  /// No description provided for @occasionGreet.
  ///
  /// In en, this message translates to:
  /// **'Send greeting on WhatsApp'**
  String get occasionGreet;

  /// No description provided for @greetBirthdayEn.
  ///
  /// In en, this message translates to:
  /// **'Happy birthday, {name} ji! 🎂 Wishing you good health, happiness and a wonderful year ahead.'**
  String greetBirthdayEn(String name);

  /// No description provided for @greetBirthdayHi.
  ///
  /// In en, this message translates to:
  /// **'जन्मदिन की हार्दिक शुभकामनाएँ, {name} जी! 🎂 आपका आने वाला साल स्वस्थ, खुशहाल और शानदार हो।'**
  String greetBirthdayHi(String name);

  /// No description provided for @greetAnniversaryEn.
  ///
  /// In en, this message translates to:
  /// **'Dear {name} ji, your {company} policy {number} completes {years} years with you today. Thank you for your trust — I\'m always here for any help.'**
  String greetAnniversaryEn(
    String name,
    String company,
    String number,
    int years,
  );

  /// No description provided for @greetAnniversaryHi.
  ///
  /// In en, this message translates to:
  /// **'प्रिय {name} जी, आपकी {company} पॉलिसी {number} ने आज {years} वर्ष पूरे किए। आपके भरोसे के लिए धन्यवाद — किसी भी मदद के लिए मैं हमेशा उपलब्ध हूँ।'**
  String greetAnniversaryHi(
    String name,
    String company,
    String number,
    int years,
  );

  /// No description provided for @followUpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups'**
  String get followUpsTitle;

  /// No description provided for @followUpsNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to follow up. When someone says \"call me next week\", add it here.'**
  String get followUpsNone;

  /// No description provided for @followUpAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get followUpAdd;

  /// No description provided for @followUpAddForClient.
  ///
  /// In en, this message translates to:
  /// **'Remind me to follow up'**
  String get followUpAddForClient;

  /// No description provided for @followUpEdit.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get followUpEdit;

  /// No description provided for @followUpSaved.
  ///
  /// In en, this message translates to:
  /// **'Follow-up saved'**
  String get followUpSaved;

  /// No description provided for @followUpClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get followUpClient;

  /// No description provided for @followUpNewPerson.
  ///
  /// In en, this message translates to:
  /// **'New person'**
  String get followUpNewPerson;

  /// No description provided for @followUpProspect.
  ///
  /// In en, this message translates to:
  /// **'{name} (new)'**
  String followUpProspect(String name);

  /// No description provided for @followUpNote.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get followUpNote;

  /// No description provided for @followUpNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Term plan quote, renewal talk'**
  String get followUpNoteHint;

  /// No description provided for @followUpDate.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get followUpDate;

  /// No description provided for @followUpToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get followUpToday;

  /// No description provided for @followUpTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get followUpTomorrow;

  /// No description provided for @followUpIn3Days.
  ///
  /// In en, this message translates to:
  /// **'In 3 days'**
  String get followUpIn3Days;

  /// No description provided for @followUpNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get followUpNextWeek;

  /// No description provided for @followUpOverdue.
  ///
  /// In en, this message translates to:
  /// **'Was due {date}'**
  String followUpOverdue(String date);

  /// No description provided for @followUpDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get followUpDone;

  /// No description provided for @duesShare.
  ///
  /// In en, this message translates to:
  /// **'Share list'**
  String get duesShare;

  /// No description provided for @duesShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium dues — {date}'**
  String duesShareTitle(String date);

  /// No description provided for @morningTitle.
  ///
  /// In en, this message translates to:
  /// **'Good morning — today in BInOne'**
  String get morningTitle;

  /// No description provided for @morningDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 premium due today} other{{count} premiums due today}}'**
  String morningDue(int count);

  /// No description provided for @morningLapsing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lapses today} other{{count} lapse today}}'**
  String morningLapsing(int count);

  /// No description provided for @morningInGrace.
  ///
  /// In en, this message translates to:
  /// **'{count} in grace'**
  String morningInGrace(int count);

  /// No description provided for @morningFollowUps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 follow-up} other{{count} follow-ups}}'**
  String morningFollowUps(int count);

  /// No description provided for @morningOccasions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 birthday or anniversary} other{{count} birthdays or anniversaries}}'**
  String morningOccasions(int count);

  /// No description provided for @loginWhy.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your mobile number. Your clients and policies stay safe and come back on any phone you sign in on.'**
  String get loginWhy;

  /// No description provided for @loginKeepData.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been using BInOne without signing in. Add your mobile number now so your data stays safe even if this phone is lost.'**
  String get loginKeepData;

  /// No description provided for @loginPhone.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number'**
  String get loginPhone;

  /// No description provided for @loginSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get loginSendCode;

  /// No description provided for @loginCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {number}'**
  String loginCodeSent(String number);

  /// No description provided for @loginCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get loginCode;

  /// No description provided for @loginCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits from the SMS'**
  String get loginCodeInvalid;

  /// No description provided for @loginVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get loginVerify;

  /// No description provided for @loginChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get loginChangeNumber;

  /// No description provided for @loginWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t match. Check the SMS and try again.'**
  String get loginWrongCode;

  /// No description provided for @loginTooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait a while and try again.'**
  String get loginTooManyTries;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Please try again.'**
  String get loginFailed;

  /// No description provided for @loginNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in by SMS isn\'t switched on for this app yet. (Firebase console: enable Phone sign-in and allow India under SMS region policy.)'**
  String get loginNotEnabled;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get accountTitle;

  /// No description provided for @accountSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {number}'**
  String accountSignedInAs(String number);

  /// No description provided for @accountSafe.
  ///
  /// In en, this message translates to:
  /// **'Your data is saved online under this number. Sign in with it on a new phone to get everything back.'**
  String get accountSafe;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get accountSignOutTitle;

  /// No description provided for @accountSignOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Your data stays saved online. Sign in again with the same number to see it.'**
  String get accountSignOutMessage;

  /// No description provided for @dataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get dataTitle;

  /// No description provided for @dataHelp.
  ///
  /// In en, this message translates to:
  /// **'Bring in clients and policies you already have, or download everything as an Excel file to keep your own copy.'**
  String get dataHelp;

  /// No description provided for @exportButton.
  ///
  /// In en, this message translates to:
  /// **'Export my data to Excel'**
  String get exportButton;

  /// No description provided for @exportShareText.
  ///
  /// In en, this message translates to:
  /// **'BInOne data export'**
  String get exportShareText;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the Excel file. Please try again.'**
  String get exportFailed;

  /// No description provided for @exportClientsSheet.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get exportClientsSheet;

  /// No description provided for @exportPoliciesSheet.
  ///
  /// In en, this message translates to:
  /// **'Policies'**
  String get exportPoliciesSheet;

  /// No description provided for @exportPaymentsSheet.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get exportPaymentsSheet;

  /// No description provided for @exportFamilyHead.
  ///
  /// In en, this message translates to:
  /// **'Family head'**
  String get exportFamilyHead;

  /// No description provided for @exportRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get exportRelation;

  /// No description provided for @exportConsent.
  ///
  /// In en, this message translates to:
  /// **'Consent recorded'**
  String get exportConsent;

  /// No description provided for @exportKind.
  ///
  /// In en, this message translates to:
  /// **'Plan kind'**
  String get exportKind;

  /// No description provided for @exportCover.
  ///
  /// In en, this message translates to:
  /// **'Cover (sum assured / insured / IDV)'**
  String get exportCover;

  /// No description provided for @exportStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get exportStatus;

  /// No description provided for @exportNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get exportNextDue;

  /// No description provided for @exportDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get exportDueDate;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Excel'**
  String get importTitle;

  /// No description provided for @importStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Get the template'**
  String get importStep1;

  /// No description provided for @importStep1Help.
  ///
  /// In en, this message translates to:
  /// **'One row per policy. Copy-paste from your diary sheet or the insurer\'s list into the \"Policies\" sheet. Columns marked * are needed.'**
  String get importStep1Help;

  /// No description provided for @importGetTemplate.
  ///
  /// In en, this message translates to:
  /// **'Share template (Excel)'**
  String get importGetTemplate;

  /// No description provided for @importTemplateShareText.
  ///
  /// In en, this message translates to:
  /// **'BInOne import template — fill the Policies sheet'**
  String get importTemplateShareText;

  /// No description provided for @importStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Choose the filled file'**
  String get importStep2;

  /// No description provided for @importStep2Help.
  ///
  /// In en, this message translates to:
  /// **'Pick the .xlsx file (from Google Sheets: File → Download → Excel).'**
  String get importStep2Help;

  /// No description provided for @importChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose Excel file'**
  String get importChooseFile;

  /// No description provided for @importUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that file. Save it as .xlsx and try again.'**
  String get importUnreadable;

  /// No description provided for @importStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Check and import'**
  String get importStep3;

  /// No description provided for @importMissingColumns.
  ///
  /// In en, this message translates to:
  /// **'These columns are missing: {columns}. Use the template\'s headers.'**
  String importMissingColumns(String columns);

  /// No description provided for @importSummary.
  ///
  /// In en, this message translates to:
  /// **'{policies, plural, =1{1 policy} other{{policies} policies}} ready, {clients, plural, =0{no new clients} =1{1 new client} other{{clients} new clients}}'**
  String importSummary(int policies, int clients);

  /// No description provided for @importIssues.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row will be skipped:} other{{count} rows will be skipped:}}'**
  String importIssues(int count);

  /// No description provided for @importIssueLine.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: {problem}'**
  String importIssueLine(int row, String problem);

  /// No description provided for @importFallback.
  ///
  /// In en, this message translates to:
  /// **'Rows without a matching code were sold under'**
  String get importFallback;

  /// No description provided for @importConsent.
  ///
  /// In en, this message translates to:
  /// **'These clients agreed to let me keep their details (consent)'**
  String get importConsent;

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'Import {count, plural, =1{1 policy} other{{count} policies}}'**
  String importButton(int count);

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Imported {policies, plural, =1{1 policy} other{{policies} policies}} and {clients, plural, =1{1 new client} other{{clients} new clients}}'**
  String importDone(int policies, int clients);

  /// No description provided for @importProblemName.
  ///
  /// In en, this message translates to:
  /// **'client name is empty'**
  String get importProblemName;

  /// No description provided for @importProblemDob.
  ///
  /// In en, this message translates to:
  /// **'date of birth is missing or wrong (DD-MM-YYYY)'**
  String get importProblemDob;

  /// No description provided for @importProblemCompany.
  ///
  /// In en, this message translates to:
  /// **'company is empty'**
  String get importProblemCompany;

  /// No description provided for @importProblemNumber.
  ///
  /// In en, this message translates to:
  /// **'policy number is empty'**
  String get importProblemNumber;

  /// No description provided for @importProblemType.
  ///
  /// In en, this message translates to:
  /// **'type must be Life, Health, Motor or Other'**
  String get importProblemType;

  /// No description provided for @importProblemStart.
  ///
  /// In en, this message translates to:
  /// **'start date is missing or wrong (DD-MM-YYYY)'**
  String get importProblemStart;

  /// No description provided for @importProblemPremium.
  ///
  /// In en, this message translates to:
  /// **'premium is missing or not a number'**
  String get importProblemPremium;

  /// No description provided for @importProblemMode.
  ///
  /// In en, this message translates to:
  /// **'mode must be Yearly, Half-yearly, Quarterly, Monthly or Single'**
  String get importProblemMode;

  /// No description provided for @importProblemPaidUpTo.
  ///
  /// In en, this message translates to:
  /// **'\"paid up to\" date is wrong (DD-MM-YYYY)'**
  String get importProblemPaidUpTo;

  /// No description provided for @importProblemDuplicate.
  ///
  /// In en, this message translates to:
  /// **'this policy number is already in BInOne (or twice in the file)'**
  String get importProblemDuplicate;

  /// No description provided for @importExampleSheet.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get importExampleSheet;

  /// No description provided for @importReadMeSheet.
  ///
  /// In en, this message translates to:
  /// **'Read me'**
  String get importReadMeSheet;

  /// No description provided for @importReadMe.
  ///
  /// In en, this message translates to:
  /// **'How to fill this file\n1. Put one policy per row in the \"Policies\" sheet. Don\'t change the headers.\n2. Client name, mobile and date of birth are repeated on each of that client\'s policies — BInOne joins them into one client.\n3. Dates as DD-MM-YYYY (e.g. 15-08-1980). Amounts in rupees, commas are fine.\n4. Type: Life, Health, Motor or Other. Mode: Yearly, Half-yearly, Quarterly, Monthly or Single.\n5. \"Premiums paid up to\": leave empty if the client is up to date.\n6. \"Sold under code\": your agency code; leave empty to choose one for all rows while importing.\n7. Families, nominees, health members and motor details can be added in the app afterwards.\nSee the \"Example\" sheet for two filled rows.'**
  String get importReadMe;

  /// No description provided for @renew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get renew;

  /// No description provided for @renewTitle.
  ///
  /// In en, this message translates to:
  /// **'Renew policy'**
  String get renewTitle;

  /// No description provided for @renewCurrentEnds.
  ///
  /// In en, this message translates to:
  /// **'This term ends on {date}. Check what changed, then save — last year is kept in the history.'**
  String renewCurrentEnds(String date);

  /// No description provided for @renewNewTerm.
  ///
  /// In en, this message translates to:
  /// **'New term'**
  String get renewNewTerm;

  /// No description provided for @renewStart.
  ///
  /// In en, this message translates to:
  /// **'New term starts on'**
  String get renewStart;

  /// No description provided for @renewSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched from {insurer} (ported)'**
  String renewSwitched(String insurer);

  /// No description provided for @renewNumberHelp.
  ///
  /// In en, this message translates to:
  /// **'Motor policies usually get a new number every year'**
  String get renewNumberHelp;

  /// No description provided for @renewPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium paid for the new term (₹)'**
  String get renewPremium;

  /// No description provided for @renewIdvHelp.
  ///
  /// In en, this message translates to:
  /// **'IDV usually drops a little every year — copy it from the new schedule'**
  String get renewIdvHelp;

  /// No description provided for @renewMotorTitle.
  ///
  /// In en, this message translates to:
  /// **'Claims & NCB'**
  String get renewMotorTitle;

  /// No description provided for @renewClaimed.
  ///
  /// In en, this message translates to:
  /// **'Was there a claim this year?'**
  String get renewClaimed;

  /// No description provided for @renewClaimFound.
  ///
  /// In en, this message translates to:
  /// **'A claim is recorded for this year'**
  String get renewClaimFound;

  /// No description provided for @renewNcb.
  ///
  /// In en, this message translates to:
  /// **'NCB {from}% → {to}%'**
  String renewNcb(int from, int to);

  /// No description provided for @renewPartExpiry.
  ///
  /// In en, this message translates to:
  /// **'{part}: new expiry'**
  String renewPartExpiry(String part);

  /// No description provided for @renewPayment.
  ///
  /// In en, this message translates to:
  /// **'Premium payment'**
  String get renewPayment;

  /// No description provided for @renewSave.
  ///
  /// In en, this message translates to:
  /// **'Save renewal'**
  String get renewSave;

  /// No description provided for @renewDone.
  ///
  /// In en, this message translates to:
  /// **'Renewed — covered till {date}'**
  String renewDone(String date);

  /// No description provided for @bannerRevivable.
  ///
  /// In en, this message translates to:
  /// **'Usually revivable until {date} — check the policy terms'**
  String bannerRevivable(String date);

  /// No description provided for @claimsTitle.
  ///
  /// In en, this message translates to:
  /// **'Claims'**
  String get claimsTitle;

  /// No description provided for @claimsNone.
  ///
  /// In en, this message translates to:
  /// **'No claims recorded.'**
  String get claimsNone;

  /// No description provided for @claimAdd.
  ///
  /// In en, this message translates to:
  /// **'Add claim'**
  String get claimAdd;

  /// No description provided for @claimEdit.
  ///
  /// In en, this message translates to:
  /// **'Update claim'**
  String get claimEdit;

  /// No description provided for @claimSaved.
  ///
  /// In en, this message translates to:
  /// **'Claim saved'**
  String get claimSaved;

  /// No description provided for @claimDate.
  ///
  /// In en, this message translates to:
  /// **'Date (admission / accident)'**
  String get claimDate;

  /// No description provided for @claimStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get claimStatus;

  /// No description provided for @claimFiled.
  ///
  /// In en, this message translates to:
  /// **'Filed'**
  String get claimFiled;

  /// No description provided for @claimApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get claimApproved;

  /// No description provided for @claimSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get claimSettled;

  /// No description provided for @claimRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get claimRejected;

  /// No description provided for @claimCashless.
  ///
  /// In en, this message translates to:
  /// **'Cashless'**
  String get claimCashless;

  /// No description provided for @claimReimbursement.
  ///
  /// In en, this message translates to:
  /// **'Reimbursement'**
  String get claimReimbursement;

  /// No description provided for @claimFor.
  ///
  /// In en, this message translates to:
  /// **'For (member or vehicle)'**
  String get claimFor;

  /// No description provided for @claimPlace.
  ///
  /// In en, this message translates to:
  /// **'Hospital / garage'**
  String get claimPlace;

  /// No description provided for @claimNumber.
  ///
  /// In en, this message translates to:
  /// **'Claim number'**
  String get claimNumber;

  /// No description provided for @claimClaimed.
  ///
  /// In en, this message translates to:
  /// **'Amount claimed (₹, optional)'**
  String get claimClaimed;

  /// No description provided for @claimSettledAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount settled (₹, optional)'**
  String get claimSettledAmount;

  /// No description provided for @claimClaimedShort.
  ///
  /// In en, this message translates to:
  /// **'claimed {amount}'**
  String claimClaimedShort(String amount);

  /// No description provided for @claimSettledShort.
  ///
  /// In en, this message translates to:
  /// **'settled {amount}'**
  String claimSettledShort(String amount);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Past years'**
  String get historyTitle;

  /// No description provided for @historyCover.
  ///
  /// In en, this message translates to:
  /// **'cover {amount}'**
  String historyCover(String amount);

  /// No description provided for @historyNcb.
  ///
  /// In en, this message translates to:
  /// **'NCB {percent}%'**
  String historyNcb(int percent);

  /// No description provided for @historyBonus.
  ///
  /// In en, this message translates to:
  /// **'bonus {amount}'**
  String historyBonus(String amount);

  /// No description provided for @policyFormUin.
  ///
  /// In en, this message translates to:
  /// **'Plan UIN (optional)'**
  String get policyFormUin;

  /// No description provided for @policyFormUinHint.
  ///
  /// In en, this message translates to:
  /// **'IRDAI plan id, e.g. 512N304V02 — on the schedule or brochure'**
  String get policyFormUinHint;

  /// No description provided for @motorChassis.
  ///
  /// In en, this message translates to:
  /// **'Chassis no. (last 5)'**
  String get motorChassis;

  /// No description provided for @motorEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine no. (last 5)'**
  String get motorEngine;

  /// No description provided for @motorChassisShort.
  ///
  /// In en, this message translates to:
  /// **'Chassis …{value}'**
  String motorChassisShort(String value);

  /// No description provided for @motorEngineShort.
  ///
  /// In en, this message translates to:
  /// **'Engine …{value}'**
  String motorEngineShort(String value);

  /// No description provided for @motorFinancier.
  ///
  /// In en, this message translates to:
  /// **'Loan with (bank / finance company)'**
  String get motorFinancier;

  /// No description provided for @motorFinancierHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty if the vehicle has no loan'**
  String get motorFinancierHint;

  /// No description provided for @motorFinancedBy.
  ///
  /// In en, this message translates to:
  /// **'Loan: {name}'**
  String motorFinancedBy(String name);

  /// No description provided for @motorTaxLine.
  ///
  /// In en, this message translates to:
  /// **'Premium before tax {base} + GST {tax}'**
  String motorTaxLine(String base, String tax);

  /// No description provided for @healthTpa.
  ///
  /// In en, this message translates to:
  /// **'Cashless help (TPA)'**
  String get healthTpa;

  /// No description provided for @healthTpaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Medi Assist, or the insurer itself'**
  String get healthTpaHint;

  /// No description provided for @healthTpaHelpline.
  ///
  /// In en, this message translates to:
  /// **'24x7 helpline'**
  String get healthTpaHelpline;

  /// No description provided for @healthCallHelpline.
  ///
  /// In en, this message translates to:
  /// **'Call helpline {number}'**
  String healthCallHelpline(String number);

  /// No description provided for @healthCardId.
  ///
  /// In en, this message translates to:
  /// **'Health card / member ID (optional)'**
  String get healthCardId;

  /// No description provided for @healthCardShort.
  ///
  /// In en, this message translates to:
  /// **'Card {id}'**
  String healthCardShort(String id);

  /// No description provided for @vehicleCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get vehicleCar;

  /// No description provided for @vehicleTwoWheeler.
  ///
  /// In en, this message translates to:
  /// **'Two-wheeler'**
  String get vehicleTwoWheeler;

  /// No description provided for @vehicleGoods.
  ///
  /// In en, this message translates to:
  /// **'Goods vehicle'**
  String get vehicleGoods;

  /// No description provided for @vehiclePassenger.
  ///
  /// In en, this message translates to:
  /// **'Taxi / bus'**
  String get vehiclePassenger;

  /// No description provided for @vehicleOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vehicleOther;

  /// No description provided for @fuelPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get fuelPetrol;

  /// No description provided for @fuelDiesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get fuelDiesel;

  /// No description provided for @fuelCng.
  ///
  /// In en, this message translates to:
  /// **'CNG'**
  String get fuelCng;

  /// No description provided for @fuelElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get fuelElectric;

  /// No description provided for @fuelHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get fuelHybrid;

  /// No description provided for @motorVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get motorVehicleTitle;

  /// No description provided for @motorRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get motorRegistration;

  /// No description provided for @motorRegistrationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. PB 10 AB 1234 — empty if not registered yet'**
  String get motorRegistrationHint;

  /// No description provided for @motorRegistrationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the number, e.g. PB10AB1234 or 22BH1234AA'**
  String get motorRegistrationInvalid;

  /// No description provided for @motorNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Not registered yet'**
  String get motorNotRegistered;

  /// No description provided for @motorVehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get motorVehicleType;

  /// No description provided for @motorMakeModel.
  ///
  /// In en, this message translates to:
  /// **'Make & model'**
  String get motorMakeModel;

  /// No description provided for @motorMakeModelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Maruti Swift VXi'**
  String get motorMakeModelHint;

  /// No description provided for @motorYear.
  ///
  /// In en, this message translates to:
  /// **'Year of manufacture'**
  String get motorYear;

  /// No description provided for @motorYearInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a year like 2021'**
  String get motorYearInvalid;

  /// No description provided for @motorFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get motorFuel;

  /// No description provided for @motorPartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cover parts'**
  String get motorPartsTitle;

  /// No description provided for @motorPartThirdParty.
  ///
  /// In en, this message translates to:
  /// **'Third-party liability'**
  String get motorPartThirdParty;

  /// No description provided for @motorPartThirdPartyHelp.
  ///
  /// In en, this message translates to:
  /// **'Compulsory by law: injury or damage to others'**
  String get motorPartThirdPartyHelp;

  /// No description provided for @motorPartOwnerPa.
  ///
  /// In en, this message translates to:
  /// **'Owner-driver accident cover'**
  String get motorPartOwnerPa;

  /// No description provided for @motorPartOwnerPaHelp.
  ///
  /// In en, this message translates to:
  /// **'Compulsory ₹15 lakh cover for the owner, unless exempt'**
  String get motorPartOwnerPaHelp;

  /// No description provided for @motorPartOccupants.
  ///
  /// In en, this message translates to:
  /// **'Passengers / pillion'**
  String get motorPartOccupants;

  /// No description provided for @motorPartOccupantsHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional: liability to people riding in the vehicle'**
  String get motorPartOccupantsHelp;

  /// No description provided for @motorPartOwnDamage.
  ///
  /// In en, this message translates to:
  /// **'Own damage'**
  String get motorPartOwnDamage;

  /// No description provided for @motorPartOwnDamageHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional: the vehicle itself — accident, theft, fire, flood'**
  String get motorPartOwnDamageHelp;

  /// No description provided for @motorOwnerPaExempt.
  ///
  /// In en, this message translates to:
  /// **'Not needed: the owner already has ₹15 lakh+ accident cover, or it\'s a company vehicle'**
  String get motorOwnerPaExempt;

  /// No description provided for @motorOwnerPaExemptShort.
  ///
  /// In en, this message translates to:
  /// **'Not needed — owner has own cover'**
  String get motorOwnerPaExemptShort;

  /// No description provided for @motorOwnerPaRequired.
  ///
  /// In en, this message translates to:
  /// **'Owner-driver cover is compulsory with third-party. Switch it on, or tick why it isn\'t needed.'**
  String get motorOwnerPaRequired;

  /// No description provided for @motorPartsRequired.
  ///
  /// In en, this message translates to:
  /// **'Switch on at least one part'**
  String get motorPartsRequired;

  /// No description provided for @motorPartPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium for this part (₹, optional)'**
  String get motorPartPremium;

  /// No description provided for @motorPartExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get motorPartExpiry;

  /// No description provided for @motorPartsTotal.
  ///
  /// In en, this message translates to:
  /// **'Parts add up to {amount}'**
  String motorPartsTotal(String amount);

  /// No description provided for @motorNotTaken.
  ///
  /// In en, this message translates to:
  /// **'Not taken'**
  String get motorNotTaken;

  /// No description provided for @motorIdv.
  ///
  /// In en, this message translates to:
  /// **'IDV — insured value (₹, optional)'**
  String get motorIdv;

  /// No description provided for @motorIdvShort.
  ///
  /// In en, this message translates to:
  /// **'IDV'**
  String get motorIdvShort;

  /// No description provided for @motorIdvHelp.
  ///
  /// In en, this message translates to:
  /// **'From the policy schedule'**
  String get motorIdvHelp;

  /// No description provided for @motorNcb.
  ///
  /// In en, this message translates to:
  /// **'No-claim bonus (NCB)'**
  String get motorNcb;

  /// No description provided for @motorNextNcb.
  ///
  /// In en, this message translates to:
  /// **'Next year if no claim: {percent}%'**
  String motorNextNcb(int percent);

  /// No description provided for @motorNcbProtected.
  ///
  /// In en, this message translates to:
  /// **'Next year if no claim: {percent}% (NCB protector keeps it after a claim)'**
  String motorNcbProtected(int percent);

  /// No description provided for @motorAddOns.
  ///
  /// In en, this message translates to:
  /// **'Add-ons'**
  String get motorAddOns;

  /// No description provided for @motorExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Expires today ({date})} =1{Expires tomorrow ({date})} other{Expires in {days} days ({date})}}'**
  String motorExpiresIn(int days, String date);

  /// No description provided for @motorExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired on {date}'**
  String motorExpired(String date);

  /// No description provided for @motorNcbKeep.
  ///
  /// In en, this message translates to:
  /// **'Renew by {date} to keep the {percent}% NCB'**
  String motorNcbKeep(String date, int percent);

  /// No description provided for @motorNcbLost.
  ///
  /// In en, this message translates to:
  /// **'NCB lost — not renewed within 90 days of expiry'**
  String get motorNcbLost;

  /// No description provided for @healthMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members covered'**
  String get healthMembersTitle;

  /// No description provided for @healthMembersOnlyProposer.
  ///
  /// In en, this message translates to:
  /// **'Only {name} is covered. For a family floater, add the others.'**
  String healthMembersOnlyProposer(String name);

  /// No description provided for @healthAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get healthAddMember;

  /// No description provided for @healthAddFamily.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 family member} other{Add whole family ({count})}}'**
  String healthAddFamily(int count);

  /// No description provided for @healthAddMemberClient.
  ///
  /// In en, this message translates to:
  /// **'Pick a client'**
  String get healthAddMemberClient;

  /// No description provided for @healthAddMemberPerson.
  ///
  /// In en, this message translates to:
  /// **'Type a person'**
  String get healthAddMemberPerson;

  /// No description provided for @healthAddMemberPersonHint.
  ///
  /// In en, this message translates to:
  /// **'For someone who isn\'t your client, e.g. a parent'**
  String get healthAddMemberPersonHint;

  /// No description provided for @healthMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get healthMemberTitle;

  /// No description provided for @healthMemberRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation to proposer'**
  String get healthMemberRelation;

  /// No description provided for @healthMemberProposer.
  ///
  /// In en, this message translates to:
  /// **'Proposer'**
  String get healthMemberProposer;

  /// No description provided for @healthMemberAge.
  ///
  /// In en, this message translates to:
  /// **'Age {age}'**
  String healthMemberAge(int age);

  /// No description provided for @healthMemberSumInsured.
  ///
  /// In en, this message translates to:
  /// **'Own sum insured (₹, only if not shared)'**
  String get healthMemberSumInsured;

  /// No description provided for @healthMemberConditions.
  ///
  /// In en, this message translates to:
  /// **'Pre-existing illnesses (optional)'**
  String get healthMemberConditions;

  /// No description provided for @healthMemberConditionsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Diabetes, BP'**
  String get healthMemberConditionsHint;

  /// No description provided for @healthMemberHas.
  ///
  /// In en, this message translates to:
  /// **'Has: {conditions}'**
  String healthMemberHas(String conditions);

  /// No description provided for @healthBonus.
  ///
  /// In en, this message translates to:
  /// **'No-claim bonus earned (₹, optional)'**
  String get healthBonus;

  /// No description provided for @healthBonusHelp.
  ///
  /// In en, this message translates to:
  /// **'Extra cover added for claim-free years'**
  String get healthBonusHelp;

  /// No description provided for @healthDeductible.
  ///
  /// In en, this message translates to:
  /// **'Deductible (₹, optional)'**
  String get healthDeductible;

  /// No description provided for @healthPeriod.
  ///
  /// In en, this message translates to:
  /// **'Policy period'**
  String get healthPeriod;

  /// No description provided for @healthWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting periods & limits'**
  String get healthWaitingTitle;

  /// No description provided for @healthWaitingSummary.
  ///
  /// In en, this message translates to:
  /// **'Usual values filled: {initial} days first, {ped} months for pre-existing illnesses, {specific} months for named diseases.'**
  String healthWaitingSummary(String initial, String ped, String specific);

  /// No description provided for @healthWaitingChange.
  ///
  /// In en, this message translates to:
  /// **'Change / add porting & limits'**
  String get healthWaitingChange;

  /// No description provided for @healthCoveredSince.
  ///
  /// In en, this message translates to:
  /// **'Continuously covered since'**
  String get healthCoveredSince;

  /// No description provided for @healthCoveredSinceHelp.
  ///
  /// In en, this message translates to:
  /// **'Only if this policy was ported or continues an older one — waiting periods count from that first date. Leave empty for a new policy.'**
  String get healthCoveredSinceHelp;

  /// No description provided for @healthPreviousInsurer.
  ///
  /// In en, this message translates to:
  /// **'Ported from (previous insurer)'**
  String get healthPreviousInsurer;

  /// No description provided for @healthInitialWaiting.
  ///
  /// In en, this message translates to:
  /// **'First waiting (days)'**
  String get healthInitialWaiting;

  /// No description provided for @healthPedWaiting.
  ///
  /// In en, this message translates to:
  /// **'Pre-existing illness waiting (months)'**
  String get healthPedWaiting;

  /// No description provided for @healthSpecificWaiting.
  ///
  /// In en, this message translates to:
  /// **'Named diseases waiting (months)'**
  String get healthSpecificWaiting;

  /// No description provided for @healthWaitingMax.
  ///
  /// In en, this message translates to:
  /// **'IRDAI allows at most {max} months'**
  String healthWaitingMax(int max);

  /// No description provided for @healthNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get healthNumberInvalid;

  /// No description provided for @healthCoPay.
  ///
  /// In en, this message translates to:
  /// **'Co-pay'**
  String get healthCoPay;

  /// No description provided for @healthPercentInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to 100'**
  String get healthPercentInvalid;

  /// No description provided for @healthRoomRent.
  ///
  /// In en, this message translates to:
  /// **'Room rent limit'**
  String get healthRoomRent;

  /// No description provided for @healthRoomRentHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Single private room'**
  String get healthRoomRentHint;

  /// No description provided for @healthTotalCover.
  ///
  /// In en, this message translates to:
  /// **'Health cover'**
  String get healthTotalCover;

  /// No description provided for @healthCoverBreakdown.
  ///
  /// In en, this message translates to:
  /// **'{sumInsured} sum insured + {bonus} bonus'**
  String healthCoverBreakdown(String sumInsured, String bonus);

  /// No description provided for @healthWaitingTimeline.
  ///
  /// In en, this message translates to:
  /// **'Waiting periods'**
  String get healthWaitingTimeline;

  /// No description provided for @healthWaitingInitial.
  ///
  /// In en, this message translates to:
  /// **'Illnesses covered'**
  String get healthWaitingInitial;

  /// No description provided for @healthWaitingPed.
  ///
  /// In en, this message translates to:
  /// **'Pre-existing illnesses covered'**
  String get healthWaitingPed;

  /// No description provided for @healthWaitingSpecific.
  ///
  /// In en, this message translates to:
  /// **'Named diseases covered'**
  String get healthWaitingSpecific;

  /// No description provided for @healthWaitingMoratorium.
  ///
  /// In en, this message translates to:
  /// **'Claim can\'t be refused for non-disclosure'**
  String get healthWaitingMoratorium;

  /// No description provided for @healthFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String healthFrom(String date);

  /// No description provided for @healthSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date} ✓'**
  String healthSince(String date);

  /// No description provided for @healthWaitingNote.
  ///
  /// In en, this message translates to:
  /// **'Counted from {date}. Accidents are covered from day one. Sum insured added later has its own waiting.'**
  String healthWaitingNote(String date);

  /// No description provided for @policyFormDuplicateNumber.
  ///
  /// In en, this message translates to:
  /// **'This policy number already exists for {company}.'**
  String policyFormDuplicateNumber(String company);

  /// No description provided for @clientPickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search clients'**
  String get clientPickerSearch;

  /// No description provided for @clientPickerAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add new client'**
  String get clientPickerAddNew;

  /// No description provided for @policyFormMaturesOn.
  ///
  /// In en, this message translates to:
  /// **'Matures on {date}'**
  String policyFormMaturesOn(String date);

  /// No description provided for @policyFormBenefits.
  ///
  /// In en, this message translates to:
  /// **'Survival benefits (money-back payouts)'**
  String get policyFormBenefits;

  /// No description provided for @policyFormAddBenefit.
  ///
  /// In en, this message translates to:
  /// **'Add payout'**
  String get policyFormAddBenefit;

  /// No description provided for @benefitDate.
  ///
  /// In en, this message translates to:
  /// **'Payout date'**
  String get benefitDate;

  /// No description provided for @benefitAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get benefitAmount;

  /// No description provided for @policyFormNominees.
  ///
  /// In en, this message translates to:
  /// **'Nominees'**
  String get policyFormNominees;

  /// No description provided for @policyFormAddNominee.
  ///
  /// In en, this message translates to:
  /// **'Add nominee'**
  String get policyFormAddNominee;

  /// No description provided for @nomineeName.
  ///
  /// In en, this message translates to:
  /// **'Nominee\'s name'**
  String get nomineeName;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get personName;

  /// No description provided for @personDob.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get personDob;

  /// No description provided for @nomineeRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation to insured (optional)'**
  String get nomineeRelation;

  /// No description provided for @nomineeDob.
  ///
  /// In en, this message translates to:
  /// **'Nominee\'s date of birth (optional)'**
  String get nomineeDob;

  /// No description provided for @nomineeShare.
  ///
  /// In en, this message translates to:
  /// **'Share (%)'**
  String get nomineeShare;

  /// No description provided for @nomineeShareInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a share from 1 to 100'**
  String get nomineeShareInvalid;

  /// No description provided for @nomineeAppointee.
  ///
  /// In en, this message translates to:
  /// **'Appointee\'s name (nominee is under 18)'**
  String get nomineeAppointee;

  /// No description provided for @nomineeSharesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Nominee shares add up to {total}%. They must total 100%.'**
  String nomineeSharesInvalid(int total);

  /// No description provided for @nomineeSummary.
  ///
  /// In en, this message translates to:
  /// **'{share}%'**
  String nomineeSummary(int share);

  /// No description provided for @nomineeAppointeeSummary.
  ///
  /// In en, this message translates to:
  /// **'Appointee: {name}'**
  String nomineeAppointeeSummary(String name);

  /// No description provided for @policyFormRiders.
  ///
  /// In en, this message translates to:
  /// **'Riders'**
  String get policyFormRiders;

  /// No description provided for @policyFormAddRider.
  ///
  /// In en, this message translates to:
  /// **'Add rider'**
  String get policyFormAddRider;

  /// No description provided for @riderName.
  ///
  /// In en, this message translates to:
  /// **'Rider name'**
  String get riderName;

  /// No description provided for @riderCover.
  ///
  /// In en, this message translates to:
  /// **'Cover (₹, optional)'**
  String get riderCover;

  /// No description provided for @riderPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium (₹, optional)'**
  String get riderPremium;

  /// No description provided for @policyFormStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get policyFormStatus;

  /// No description provided for @policyFormNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get policyFormNote;

  /// No description provided for @policyFormSource.
  ///
  /// In en, this message translates to:
  /// **'Sold by'**
  String get policyFormSource;

  /// No description provided for @policyFormDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete policy'**
  String get policyFormDelete;

  /// No description provided for @policyFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this policy?'**
  String get policyFormDeleteTitle;

  /// No description provided for @policyFormDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'{company} · {number} will be removed.'**
  String policyFormDeleteMessage(String company, String number);

  /// No description provided for @policyNotFound.
  ///
  /// In en, this message translates to:
  /// **'This policy no longer exists.'**
  String get policyNotFound;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @sourceSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Who sold this policy?'**
  String get sourceSheetTitle;

  /// No description provided for @sourceSheetOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'PolicyBazaar, insurer\'s website…'**
  String get sourceSheetOnlineHint;

  /// No description provided for @sourceSheetAgentHint.
  ///
  /// In en, this message translates to:
  /// **'Policy sold by another agent; you service it'**
  String get sourceSheetAgentHint;

  /// No description provided for @sourcePlatform.
  ///
  /// In en, this message translates to:
  /// **'Website / app (optional)'**
  String get sourcePlatform;

  /// No description provided for @sourceAgentName.
  ///
  /// In en, this message translates to:
  /// **'Agent\'s name'**
  String get sourceAgentName;

  /// No description provided for @sourceAgentPhone.
  ///
  /// In en, this message translates to:
  /// **'Agent\'s mobile (optional)'**
  String get sourceAgentPhone;

  /// No description provided for @sourceAgentCode.
  ///
  /// In en, this message translates to:
  /// **'Agent\'s code (optional)'**
  String get sourceAgentCode;

  /// No description provided for @sourceOnlineWith.
  ///
  /// In en, this message translates to:
  /// **'Online · {platform}'**
  String sourceOnlineWith(String platform);

  /// No description provided for @sourceAgentLabel.
  ///
  /// In en, this message translates to:
  /// **'Agent: {name}'**
  String sourceAgentLabel(String name);

  /// No description provided for @sourceUnknownCode.
  ///
  /// In en, this message translates to:
  /// **'A deleted code'**
  String get sourceUnknownCode;

  /// No description provided for @policyDetailsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit policy'**
  String get policyDetailsEdit;

  /// No description provided for @policyDetailsPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get policyDetailsPeople;

  /// No description provided for @policyDetailsProposer.
  ///
  /// In en, this message translates to:
  /// **'Proposer'**
  String get policyDetailsProposer;

  /// No description provided for @policyDetailsInsured.
  ///
  /// In en, this message translates to:
  /// **'Insured'**
  String get policyDetailsInsured;

  /// No description provided for @policyDetailsPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get policyDetailsPremium;

  /// No description provided for @policyDetailsPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get policyDetailsPayment;

  /// No description provided for @policyDetailsStart.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get policyDetailsStart;

  /// No description provided for @policyDetailsTerm.
  ///
  /// In en, this message translates to:
  /// **'Policy term'**
  String get policyDetailsTerm;

  /// No description provided for @policyDetailsPpt.
  ///
  /// In en, this message translates to:
  /// **'Pays premiums for'**
  String get policyDetailsPpt;

  /// No description provided for @policyDetailsMaturityDate.
  ///
  /// In en, this message translates to:
  /// **'Maturity date'**
  String get policyDetailsMaturityDate;

  /// No description provided for @policyDetailsMaturityGuaranteed.
  ///
  /// In en, this message translates to:
  /// **'Maturity (guaranteed)'**
  String get policyDetailsMaturityGuaranteed;

  /// No description provided for @policyDetailsMaturityAt4.
  ///
  /// In en, this message translates to:
  /// **'Maturity at 4% (not guaranteed)'**
  String get policyDetailsMaturityAt4;

  /// No description provided for @policyDetailsMaturityAt8.
  ///
  /// In en, this message translates to:
  /// **'Maturity at 8% (not guaranteed)'**
  String get policyDetailsMaturityAt8;

  /// No description provided for @policyDetailsPension.
  ///
  /// In en, this message translates to:
  /// **'Pension'**
  String get policyDetailsPension;

  /// No description provided for @policyDetailsPensionStart.
  ///
  /// In en, this message translates to:
  /// **'Pension starts'**
  String get policyDetailsPensionStart;

  /// No description provided for @policyDetailsKind.
  ///
  /// In en, this message translates to:
  /// **'Plan kind'**
  String get policyDetailsKind;

  /// No description provided for @policyDetailsBenefits.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get policyDetailsBenefits;

  /// No description provided for @policyDetailsPayoutOn.
  ///
  /// In en, this message translates to:
  /// **'Payout on {date}'**
  String policyDetailsPayoutOn(String date);

  /// No description provided for @policyDetailsSumAssured.
  ///
  /// In en, this message translates to:
  /// **'Sum assured'**
  String get policyDetailsSumAssured;

  /// No description provided for @policyDetailsPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get policyDetailsPlan;

  /// No description provided for @clientPoliciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Policies'**
  String get clientPoliciesTitle;

  /// No description provided for @clientPoliciesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No policies yet.'**
  String get clientPoliciesEmpty;

  /// No description provided for @clientAddPolicy.
  ///
  /// In en, this message translates to:
  /// **'Add policy'**
  String get clientAddPolicy;

  /// No description provided for @statusAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (in force / grace / lapsed)'**
  String get statusAuto;

  /// No description provided for @statusInGrace.
  ///
  /// In en, this message translates to:
  /// **'In grace'**
  String get statusInGrace;

  /// No description provided for @policyFormPaidUpTo.
  ///
  /// In en, this message translates to:
  /// **'Premiums paid up to (optional)'**
  String get policyFormPaidUpTo;

  /// No description provided for @policyFormPaidUpToHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = paid every premium so far'**
  String get policyFormPaidUpToHint;

  /// No description provided for @bannerNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next premium due on {date}'**
  String bannerNextDue(String date);

  /// No description provided for @bannerNothingDue.
  ///
  /// In en, this message translates to:
  /// **'No premium due'**
  String get bannerNothingDue;

  /// No description provided for @bannerInGrace.
  ///
  /// In en, this message translates to:
  /// **'Premium of {date} unpaid · {days, plural, =0{last day of grace} =1{1 day of grace left} other{{days} days of grace left}}'**
  String bannerInGrace(String date, int days);

  /// No description provided for @bannerLapsed.
  ///
  /// In en, this message translates to:
  /// **'Premium of {date} not paid; grace ended {end}'**
  String bannerLapsed(String date, String end);

  /// No description provided for @bannerMatured.
  ///
  /// In en, this message translates to:
  /// **'This policy has matured'**
  String get bannerMatured;

  /// No description provided for @bannerClosed.
  ///
  /// In en, this message translates to:
  /// **'Set by you; no premiums tracked'**
  String get bannerClosed;

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get markPaid;

  /// No description provided for @remindWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get remindWhatsApp;

  /// No description provided for @markPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium paid'**
  String get markPaidTitle;

  /// No description provided for @markPaidFor.
  ///
  /// In en, this message translates to:
  /// **'For the premium due on {date}'**
  String markPaidFor(String date);

  /// No description provided for @markPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on *'**
  String get markPaidOn;

  /// No description provided for @markPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹) *'**
  String get markPaidAmount;

  /// No description provided for @markPaidMethod.
  ///
  /// In en, this message translates to:
  /// **'How was it paid?'**
  String get markPaidMethod;

  /// No description provided for @methodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get methodCash;

  /// No description provided for @methodCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get methodCheque;

  /// No description provided for @methodOnline.
  ///
  /// In en, this message translates to:
  /// **'Online / UPI'**
  String get methodOnline;

  /// No description provided for @methodAutoDebit.
  ///
  /// In en, this message translates to:
  /// **'Auto-debit'**
  String get methodAutoDebit;

  /// No description provided for @markPaidReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt number (optional)'**
  String get markPaidReceipt;

  /// No description provided for @markPaidDone.
  ///
  /// In en, this message translates to:
  /// **'Premium recorded ✓  Next due {date}'**
  String markPaidDone(String date);

  /// No description provided for @markPaidDoneNoMore.
  ///
  /// In en, this message translates to:
  /// **'Premium recorded ✓  All premiums paid!'**
  String get markPaidDoneNoMore;

  /// No description provided for @paymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsTitle;

  /// No description provided for @paymentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded yet.'**
  String get paymentsEmpty;

  /// No description provided for @paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Due {due} · paid {paid} · {method}'**
  String paymentDetails(String due, String paid, String method);

  /// No description provided for @paymentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this payment'**
  String get paymentRemove;

  /// No description provided for @paymentRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this payment?'**
  String get paymentRemoveTitle;

  /// No description provided for @paymentRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'The premium due on {date} will show as unpaid again.'**
  String paymentRemoveMessage(String date);

  /// No description provided for @duesOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue · in grace'**
  String get duesOverdue;

  /// No description provided for @duesToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get duesToday;

  /// No description provided for @duesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get duesThisWeek;

  /// No description provided for @duesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get duesThisMonth;

  /// No description provided for @duesLapsed.
  ///
  /// In en, this message translates to:
  /// **'Lapsed · needs revival'**
  String get duesLapsed;

  /// No description provided for @duesToCollect.
  ///
  /// In en, this message translates to:
  /// **'To collect in the next 30 days'**
  String get duesToCollect;

  /// No description provided for @duesAllClearTitle.
  ///
  /// In en, this message translates to:
  /// **'All clear! 🎉'**
  String get duesAllClearTitle;

  /// No description provided for @duesAllClearMessage.
  ///
  /// In en, this message translates to:
  /// **'No premiums are due in the next 30 days.'**
  String get duesAllClearMessage;

  /// No description provided for @duesInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{Tomorrow} other{In {days} days}}'**
  String duesInDays(int days);

  /// No description provided for @duesGraceLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last day of grace!} =1{1 day of grace left} other{{days} days of grace left}}'**
  String duesGraceLeft(int days);

  /// No description provided for @duesWasDue.
  ///
  /// In en, this message translates to:
  /// **'Was due {date}'**
  String duesWasDue(String date);

  /// No description provided for @reminderLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Send the reminder in'**
  String get reminderLanguageTitle;

  /// No description provided for @reminderEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get reminderEnglish;

  /// No description provided for @reminderHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी (Hindi)'**
  String get reminderHindi;

  /// No description provided for @reminderDueEn.
  ///
  /// In en, this message translates to:
  /// **'Namaste {name} ji, your {company} policy {number} premium of {amount} is due on {date}. Please pay on time to keep your policy active. Thank you.'**
  String reminderDueEn(
    String name,
    String company,
    String number,
    String amount,
    String date,
  );

  /// No description provided for @reminderOverdueEn.
  ///
  /// In en, this message translates to:
  /// **'Namaste {name} ji, your {company} policy {number} premium of {amount} was due on {date}. Please pay by {graceEnd} (last day of the grace period) to keep your policy active. Thank you.'**
  String reminderOverdueEn(
    String name,
    String company,
    String number,
    String amount,
    String date,
    String graceEnd,
  );

  /// No description provided for @reminderLapsedEn.
  ///
  /// In en, this message translates to:
  /// **'Namaste {name} ji, your {company} policy {number} has lapsed because the premium of {amount} due on {date} was not paid. Please contact me to revive it. Thank you.'**
  String reminderLapsedEn(
    String name,
    String company,
    String number,
    String amount,
    String date,
  );

  /// No description provided for @reminderDueHi.
  ///
  /// In en, this message translates to:
  /// **'नमस्ते {name} जी, आपकी {company} पॉलिसी {number} का {amount} प्रीमियम {date} को देय है। पॉलिसी चालू रखने के लिए कृपया समय पर भुगतान करें। धन्यवाद।'**
  String reminderDueHi(
    String name,
    String company,
    String number,
    String amount,
    String date,
  );

  /// No description provided for @reminderOverdueHi.
  ///
  /// In en, this message translates to:
  /// **'नमस्ते {name} जी, आपकी {company} पॉलिसी {number} का {amount} प्रीमियम {date} को देय था। पॉलिसी चालू रखने के लिए कृपया {graceEnd} (ग्रेस अवधि का अंतिम दिन) तक भुगतान करें। धन्यवाद।'**
  String reminderOverdueHi(
    String name,
    String company,
    String number,
    String amount,
    String date,
    String graceEnd,
  );

  /// No description provided for @reminderLapsedHi.
  ///
  /// In en, this message translates to:
  /// **'नमस्ते {name} जी, {date} को देय {amount} प्रीमियम न भरने के कारण आपकी {company} पॉलिसी {number} लैप्स हो गई है। इसे फिर से चालू करने के लिए कृपया मुझसे संपर्क करें। धन्यवाद।'**
  String reminderLapsedHi(
    String name,
    String company,
    String number,
    String amount,
    String date,
  );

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

  /// No description provided for @demoTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo data (testing only)'**
  String get demoTitle;

  /// No description provided for @demoHelp.
  ///
  /// In en, this message translates to:
  /// **'Fill the app with {clients} made-up clients and {policies} policies (LIC, HDFC Life, Niva Bupa, HDFC Ergo, Star Health, Acko, Tata AIG) to try every screen. They are marked DEMO.'**
  String demoHelp(int clients, int policies);

  /// No description provided for @demoLoad.
  ///
  /// In en, this message translates to:
  /// **'Load demo data'**
  String get demoLoad;

  /// No description provided for @demoReload.
  ///
  /// In en, this message translates to:
  /// **'Load demo data again'**
  String get demoReload;

  /// No description provided for @demoLoadTitle.
  ///
  /// In en, this message translates to:
  /// **'Load demo data?'**
  String get demoLoadTitle;

  /// No description provided for @demoLoadMessage.
  ///
  /// In en, this message translates to:
  /// **'Adds made-up codes, clients and policies marked DEMO, with dates around today so Dues has work in it. Their phone numbers are invented — don\'t send them WhatsApp reminders. You can remove them all later; your own records are never touched.'**
  String get demoLoadMessage;

  /// No description provided for @demoLoaded.
  ///
  /// In en, this message translates to:
  /// **'Demo data loaded — open Home or Dues'**
  String get demoLoaded;

  /// No description provided for @demoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove demo data'**
  String get demoRemove;

  /// No description provided for @demoRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete every DEMO code, client and policy (and their payments)? Your own records stay.'**
  String get demoRemoveMessage;

  /// No description provided for @demoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Demo data removed'**
  String get demoRemoved;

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
  /// **'{count, plural, =1{1 policy is} other{{count} policies are}} sold under this code, so it can\'t be deleted.'**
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
