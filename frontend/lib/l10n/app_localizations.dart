import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_as.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_or.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_ur.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('as'),
    Locale('bn'),
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('mr'),
    Locale('or'),
    Locale('pa'),
    Locale('ta'),
    Locale('te'),
    Locale('ur'),
  ];

  /// No description provided for @menuMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get menuMyProfile;

  /// No description provided for @menuBookWorker.
  ///
  /// In en, this message translates to:
  /// **'Book Worker'**
  String get menuBookWorker;

  /// No description provided for @menuMyBooking.
  ///
  /// In en, this message translates to:
  /// **'My Booking'**
  String get menuMyBooking;

  /// No description provided for @menuBookingHistory.
  ///
  /// In en, this message translates to:
  /// **'Booking History'**
  String get menuBookingHistory;

  /// No description provided for @menuPayments.
  ///
  /// In en, this message translates to:
  /// **'Payment and Transaction'**
  String get menuPayments;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @menuLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get menuLogout;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get settingsHelp;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get settingsTerms;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About AgriHire'**
  String get settingsAbout;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This section is coming soon.'**
  String get comingSoon;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @customerProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Customer profile'**
  String get customerProfileTooltip;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @helloName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloName(String name);

  /// No description provided for @homeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What would you like a hand with today?'**
  String get homeQuestion;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'YOUR AGRIHIRE ACCOUNT'**
  String get yourAccount;

  /// No description provided for @exploreServices.
  ///
  /// In en, this message translates to:
  /// **'Explore services'**
  String get exploreServices;

  /// No description provided for @serviceCoconut.
  ///
  /// In en, this message translates to:
  /// **'Coconut plucking'**
  String get serviceCoconut;

  /// No description provided for @serviceGrass.
  ///
  /// In en, this message translates to:
  /// **'Grass cutting'**
  String get serviceGrass;

  /// No description provided for @serviceFarming.
  ///
  /// In en, this message translates to:
  /// **'Farming'**
  String get serviceFarming;

  /// No description provided for @serviceHarvesting.
  ///
  /// In en, this message translates to:
  /// **'Harvesting'**
  String get serviceHarvesting;

  /// No description provided for @serviceWeeding.
  ///
  /// In en, this message translates to:
  /// **'Weeding & planting'**
  String get serviceWeeding;

  /// No description provided for @serviceOther.
  ///
  /// In en, this message translates to:
  /// **'Other services'**
  String get serviceOther;

  /// No description provided for @homeTagline.
  ///
  /// In en, this message translates to:
  /// **'Your farm, your pace. Find trusted local help when you need it.'**
  String get homeTagline;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AgriHire'**
  String get welcome;

  /// No description provided for @welcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AgriHire, {name}'**
  String welcomeName(String name);

  /// No description provided for @setupIntro.
  ///
  /// In en, this message translates to:
  /// **'Let’s set up your customer profile so local workers can connect with you.'**
  String get setupIntro;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @myProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfileTitle;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @accountNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'AGRIHIRE ACCOUNT NUMBER'**
  String get accountNumberLabel;

  /// No description provided for @editHint.
  ///
  /// In en, this message translates to:
  /// **'Your saved details. Edit any field and tap Save.'**
  String get editHint;

  /// No description provided for @setupHint.
  ///
  /// In en, this message translates to:
  /// **'Add your contact and address details to finish setting up your customer account.'**
  String get setupHint;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose profile photo'**
  String get choosePhoto;

  /// No description provided for @photoOptional.
  ///
  /// In en, this message translates to:
  /// **'Profile photo (optional)'**
  String get photoOptional;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photoWillBeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your photo will be deleted when you tap Save.'**
  String get photoWillBeDeleted;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @nameField.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameField;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email address (optional)'**
  String get emailOptional;

  /// No description provided for @verifiedMobile.
  ///
  /// In en, this message translates to:
  /// **'Verified mobile number'**
  String get verifiedMobile;

  /// No description provided for @verifiedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verified number unavailable'**
  String get verifiedUnavailable;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State / Union Territory'**
  String get stateLabel;

  /// No description provided for @stateField.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateField;

  /// No description provided for @districtLabel.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get districtLabel;

  /// No description provided for @localityLabel.
  ///
  /// In en, this message translates to:
  /// **'City / Town / Village'**
  String get localityLabel;

  /// No description provided for @locationSource.
  ///
  /// In en, this message translates to:
  /// **'Location list: Government of India Local Government Directory (LGD), Jal Jeevan Mission and GeoNames (CC BY 4.0).'**
  String get locationSource;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address (exact location)'**
  String get addressLabel;

  /// No description provided for @addressField.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressField;

  /// No description provided for @pinCode.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get pinCode;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveAndContinue;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get profileSaved;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'{field} is required.'**
  String requiredField(String field);

  /// No description provided for @maxLengthField.
  ///
  /// In en, this message translates to:
  /// **'{field} must be {max} characters or fewer.'**
  String maxLengthField(String field, int max);

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @invalidPin.
  ///
  /// In en, this message translates to:
  /// **'PIN code must contain exactly 6 digits.'**
  String get invalidPin;

  /// No description provided for @completeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please complete each required field before continuing.'**
  String get completeRequired;

  /// No description provided for @photoTypeError.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPG, PNG, or WebP image.'**
  String get photoTypeError;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This photo is too large. Choose a smaller one.'**
  String get photoTooLarge;

  /// No description provided for @photoAccessUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo access is unavailable. You can continue without a photo.'**
  String get photoAccessUnavailable;

  /// No description provided for @signInRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in could not be refreshed. Check your connection and retry.'**
  String get signInRefreshFailed;

  /// No description provided for @locationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Location data could not be loaded. Please retry.'**
  String get locationLoadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @selectState.
  ///
  /// In en, this message translates to:
  /// **'Select state or union territory'**
  String get selectState;

  /// No description provided for @selectDistrict.
  ///
  /// In en, this message translates to:
  /// **'Select district'**
  String get selectDistrict;

  /// No description provided for @selectLocality.
  ///
  /// In en, this message translates to:
  /// **'Select city, town or village'**
  String get selectLocality;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @useTyped.
  ///
  /// In en, this message translates to:
  /// **'Use \"{value}\"'**
  String useTyped(String value);

  /// No description provided for @notInList.
  ///
  /// In en, this message translates to:
  /// **'Not in the list? Enter it yourself.'**
  String get notInList;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches found.'**
  String get noMatches;

  /// No description provided for @cityTown.
  ///
  /// In en, this message translates to:
  /// **'City / Town'**
  String get cityTown;

  /// No description provided for @villagePanchayat.
  ///
  /// In en, this message translates to:
  /// **'Village / Panchayat'**
  String get villagePanchayat;

  /// No description provided for @hamletLocality.
  ///
  /// In en, this message translates to:
  /// **'Hamlet / Locality'**
  String get hamletLocality;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'We could not reach AgriHire. Check your connection and retry.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to respond. Please retry.'**
  String get errorTimeout;

  /// No description provided for @errorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'AgriHire returned an invalid response. Please retry.'**
  String get errorInvalidResponse;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has expired. Please sign in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorSuspended.
  ///
  /// In en, this message translates to:
  /// **'This customer account is suspended.'**
  String get errorSuspended;

  /// No description provided for @errorStateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AgriHire is not available in this state yet.'**
  String get errorStateUnavailable;

  /// No description provided for @accountOnHold.
  ///
  /// In en, this message translates to:
  /// **'Your account is on hold. You can view it but not make changes. Contact AgriHire support.'**
  String get accountOnHold;

  /// No description provided for @errorInvalidDetails.
  ///
  /// In en, this message translates to:
  /// **'Some details are not valid. Check them and retry.'**
  String get errorInvalidDetails;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please retry.'**
  String get errorGeneric;

  /// No description provided for @languageHint.
  ///
  /// In en, this message translates to:
  /// **'The language you choose is saved to your account.'**
  String get languageHint;

  /// No description provided for @languageSaved.
  ///
  /// In en, this message translates to:
  /// **'Language updated.'**
  String get languageSaved;

  /// No description provided for @helpContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get helpContactTitle;

  /// No description provided for @helpContactPending.
  ///
  /// In en, this message translates to:
  /// **'Support contact details will be added soon.'**
  String get helpContactPending;

  /// No description provided for @helpPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get helpPhone;

  /// No description provided for @helpEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get helpEmail;

  /// No description provided for @helpHours.
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get helpHours;

  /// No description provided for @comingSoonShort.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonShort;

  /// No description provided for @helpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get helpFaqTitle;

  /// No description provided for @faqProfileQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I update my profile?'**
  String get faqProfileQuestion;

  /// No description provided for @faqProfileAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open the menu, tap My Profile, change your details and tap Save.'**
  String get faqProfileAnswer;

  /// No description provided for @faqLanguageQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I change the language?'**
  String get faqLanguageQuestion;

  /// No description provided for @faqLanguageAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open the menu, tap Settings, then Language, and choose your language.'**
  String get faqLanguageAnswer;

  /// No description provided for @faqPhotoQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I delete my profile photo?'**
  String get faqPhotoQuestion;

  /// No description provided for @faqPhotoAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open My Profile, tap Remove photo, then tap Save.'**
  String get faqPhotoAnswer;

  /// No description provided for @faqBookingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Can I book a worker now?'**
  String get faqBookingQuestion;

  /// No description provided for @faqBookingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Booking is not available yet. It is coming soon.'**
  String get faqBookingAnswer;

  /// No description provided for @draftNotice.
  ///
  /// In en, this message translates to:
  /// **'This is a draft and may change. If a translation differs from the English text, the English text applies.'**
  String get draftNotice;

  /// No description provided for @aboutIntro.
  ///
  /// In en, this message translates to:
  /// **'AgriHire connects customers with local wage workers for farm and outdoor jobs.'**
  String get aboutIntro;

  /// No description provided for @aboutServices.
  ///
  /// In en, this message translates to:
  /// **'Services include coconut plucking, grass cutting, farming, harvesting, weeding and planting.'**
  String get aboutServices;

  /// No description provided for @aboutStatus.
  ///
  /// In en, this message translates to:
  /// **'You can create your profile today. Worker booking and payments are coming soon.'**
  String get aboutStatus;

  /// No description provided for @termsUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Using AgriHire'**
  String get termsUseTitle;

  /// No description provided for @termsUseBody.
  ///
  /// In en, this message translates to:
  /// **'By using AgriHire, you agree to these terms. If you do not agree, please do not use the app.'**
  String get termsUseBody;

  /// No description provided for @termsAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get termsAccountTitle;

  /// No description provided for @termsAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You sign in with your mobile number and a one-time password (OTP). Give correct information, keep your phone and OTP safe, and tell us if someone else uses your account.'**
  String get termsAccountBody;

  /// No description provided for @termsServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get termsServicesTitle;

  /// No description provided for @termsServicesBody.
  ///
  /// In en, this message translates to:
  /// **'AgriHire helps customers find local workers. Booking and payments are not available yet. Their terms will be added before they start.'**
  String get termsServicesBody;

  /// No description provided for @termsConductTitle.
  ///
  /// In en, this message translates to:
  /// **'Acceptable use'**
  String get termsConductTitle;

  /// No description provided for @termsConductBody.
  ///
  /// In en, this message translates to:
  /// **'Do not use AgriHire for anything illegal, harmful or dishonest. Do not give false details or misuse another person\'s information.'**
  String get termsConductBody;

  /// No description provided for @termsSuspendTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get termsSuspendTitle;

  /// No description provided for @termsSuspendBody.
  ///
  /// In en, this message translates to:
  /// **'We may suspend an account that breaks these terms or puts others at risk.'**
  String get termsSuspendBody;

  /// No description provided for @termsChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes and law'**
  String get termsChangesTitle;

  /// No description provided for @termsChangesBody.
  ///
  /// In en, this message translates to:
  /// **'We may update these terms and will show the latest version in the app. These terms are governed by the laws of India.'**
  String get termsChangesBody;

  /// No description provided for @privacyCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'Information we collect'**
  String get privacyCollectTitle;

  /// No description provided for @privacyCollectBody.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number, name, address, state, district, city or village, PIN code and language choice. Email address and profile photo are optional.'**
  String get privacyCollectBody;

  /// No description provided for @privacyUseTitle.
  ///
  /// In en, this message translates to:
  /// **'How we use it'**
  String get privacyUseTitle;

  /// No description provided for @privacyUseBody.
  ///
  /// In en, this message translates to:
  /// **'To sign you in, show your profile, and connect you with local workers when booking becomes available.'**
  String get privacyUseBody;

  /// No description provided for @privacyShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing and service providers'**
  String get privacyShareTitle;

  /// No description provided for @privacyShareBody.
  ///
  /// In en, this message translates to:
  /// **'We do not sell your personal information. We use Google Firebase for phone sign-in, MongoDB to store data, and Render to host the service.'**
  String get privacyShareBody;

  /// No description provided for @privacyControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get privacyControlTitle;

  /// No description provided for @privacyControlBody.
  ///
  /// In en, this message translates to:
  /// **'You can edit your details or delete your photo in My Profile. To ask us to delete your account or data, contact AgriHire support.'**
  String get privacyControlBody;

  /// No description provided for @privacyChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes to this policy'**
  String get privacyChangesTitle;

  /// No description provided for @privacyChangesBody.
  ///
  /// In en, this message translates to:
  /// **'We may update this policy and will show the latest version in the app.'**
  String get privacyChangesBody;

  /// No description provided for @stateName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, s1{Jammu And Kashmir} s2{Himachal Pradesh} s3{Punjab} s4{Chandigarh} s5{Uttarakhand} s6{Haryana} s7{Delhi} s8{Rajasthan} s9{Uttar Pradesh} s10{Bihar} s11{Sikkim} s12{Arunachal Pradesh} s13{Nagaland} s14{Manipur} s15{Mizoram} s16{Tripura} s17{Meghalaya} s18{Assam} s19{West Bengal} s20{Jharkhand} s21{Odisha} s22{Chhattisgarh} s23{Madhya Pradesh} s24{Gujarat} s27{Maharashtra} s28{Andhra Pradesh} s29{Karnataka} s30{Goa} s31{Lakshadweep} s32{Kerala} s33{Tamil Nadu} s34{Puducherry} s35{Andaman And Nicobar Islands} s36{Telangana} s37{Ladakh} s38{The Dadra And Nagar Haveli And Daman And Diu} other{}}'**
  String stateName(String code);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'as',
    'bn',
    'en',
    'gu',
    'hi',
    'kn',
    'ml',
    'mr',
    'or',
    'pa',
    'ta',
    'te',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'as':
      return AppLocalizationsAs();
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'or':
      return AppLocalizationsOr();
    case 'pa':
      return AppLocalizationsPa();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
