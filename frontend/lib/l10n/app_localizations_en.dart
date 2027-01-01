// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get menuMyProfile => 'My Profile';

  @override
  String get menuBookWorker => 'Book Worker';

  @override
  String get menuMyBooking => 'My Booking';

  @override
  String get menuBookingHistory => 'Booking History';

  @override
  String get menuPayments => 'Payment and Transaction';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuLogout => 'Logout';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsHelp => 'Help & Support';

  @override
  String get settingsTerms => 'Terms and Conditions';

  @override
  String get settingsPrivacy => 'Privacy Policy';

  @override
  String get settingsAbout => 'About AgriHire';

  @override
  String get comingSoon => 'This section is coming soon.';

  @override
  String get openMenu => 'Open menu';

  @override
  String get customerProfileTooltip => 'Customer profile';

  @override
  String get hello => 'Hello';

  @override
  String helloName(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeQuestion => 'What would you like a hand with today?';

  @override
  String get yourAccount => 'YOUR AGRIHIRE ACCOUNT';

  @override
  String get exploreServices => 'Explore services';

  @override
  String get serviceCoconut => 'Coconut plucking';

  @override
  String get serviceGrass => 'Grass cutting';

  @override
  String get serviceFarming => 'Farming';

  @override
  String get serviceHarvesting => 'Harvesting';

  @override
  String get serviceWeeding => 'Weeding & planting';

  @override
  String get serviceOther => 'Other services';

  @override
  String get homeTagline =>
      'Your farm, your pace. Find trusted local help when you need it.';

  @override
  String get welcome => 'Welcome to AgriHire';

  @override
  String welcomeName(String name) {
    return 'Welcome to AgriHire, $name';
  }

  @override
  String get setupIntro =>
      'Let’s set up your customer profile so local workers can connect with you.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get myProfileTitle => 'My profile';

  @override
  String get personalDetails => 'Personal details';

  @override
  String get accountNumberLabel => 'AGRIHIRE ACCOUNT NUMBER';

  @override
  String get editHint => 'Your saved details. Edit any field and tap Save.';

  @override
  String get setupHint =>
      'Add your contact and address details to finish setting up your customer account.';

  @override
  String get choosePhoto => 'Choose profile photo';

  @override
  String get photoOptional => 'Profile photo (optional)';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoWillBeDeleted =>
      'Your photo will be deleted when you tap Save.';

  @override
  String get fullName => 'Full name';

  @override
  String get nameField => 'Name';

  @override
  String get emailOptional => 'Email address (optional)';

  @override
  String get verifiedMobile => 'Verified mobile number';

  @override
  String get verifiedUnavailable => 'Verified number unavailable';

  @override
  String get stateLabel => 'State / Union Territory';

  @override
  String get stateField => 'State';

  @override
  String get districtLabel => 'District';

  @override
  String get localityLabel => 'City / Town / Village';

  @override
  String get locationSource =>
      'Location list: Government of India Local Government Directory (LGD), Jal Jeevan Mission and GeoNames (CC BY 4.0).';

  @override
  String get addressLabel => 'Address (exact location)';

  @override
  String get addressField => 'Address';

  @override
  String get pinCode => 'PIN code';

  @override
  String get save => 'Save';

  @override
  String get saveAndContinue => 'Save and continue';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String requiredField(String field) {
    return '$field is required.';
  }

  @override
  String maxLengthField(String field, int max) {
    return '$field must be $max characters or fewer.';
  }

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get invalidPin => 'PIN code must contain exactly 6 digits.';

  @override
  String get completeRequired =>
      'Please complete each required field before continuing.';

  @override
  String get photoTypeError => 'Choose a JPG, PNG, or WebP image.';

  @override
  String get photoTooLarge => 'This photo is too large. Choose a smaller one.';

  @override
  String get photoAccessUnavailable =>
      'Photo access is unavailable. You can continue without a photo.';

  @override
  String get signInRefreshFailed =>
      'Your sign-in could not be refreshed. Check your connection and retry.';

  @override
  String get locationLoadError =>
      'Location data could not be loaded. Please retry.';

  @override
  String get retry => 'Retry';

  @override
  String get selectState => 'Select state or union territory';

  @override
  String get selectDistrict => 'Select district';

  @override
  String get selectLocality => 'Select city, town or village';

  @override
  String get search => 'Search';

  @override
  String useTyped(String value) {
    return 'Use \"$value\"';
  }

  @override
  String get notInList => 'Not in the list? Enter it yourself.';

  @override
  String get noMatches => 'No matches found.';

  @override
  String get cityTown => 'City / Town';

  @override
  String get villagePanchayat => 'Village / Panchayat';

  @override
  String get hamletLocality => 'Hamlet / Locality';

  @override
  String get errorNetwork =>
      'We could not reach AgriHire. Check your connection and retry.';

  @override
  String get errorTimeout =>
      'The server is taking too long to respond. Please retry.';

  @override
  String get errorInvalidResponse =>
      'AgriHire returned an invalid response. Please retry.';

  @override
  String get errorSessionExpired =>
      'Your sign-in has expired. Please sign in again.';

  @override
  String get errorSuspended => 'This customer account is suspended.';

  @override
  String get errorStateUnavailable =>
      'AgriHire is not available in this state yet.';

  @override
  String get accountOnHold =>
      'Your account is on hold. You can view it but not make changes. Contact AgriHire support.';

  @override
  String get errorInvalidDetails =>
      'Some details are not valid. Check them and retry.';

  @override
  String get errorGeneric => 'Something went wrong. Please retry.';

  @override
  String get languageHint =>
      'The language you choose is saved to your account.';

  @override
  String get languageSaved => 'Language updated.';

  @override
  String get helpContactTitle => 'Contact us';

  @override
  String get helpContactPending =>
      'Support contact details will be added soon.';

  @override
  String get helpPhone => 'Phone';

  @override
  String get helpEmail => 'Email';

  @override
  String get helpHours => 'Working hours';

  @override
  String get comingSoonShort => 'Coming soon';

  @override
  String get helpFaqTitle => 'Common questions';

  @override
  String get faqProfileQuestion => 'How do I update my profile?';

  @override
  String get faqProfileAnswer =>
      'Open the menu, tap My Profile, change your details and tap Save.';

  @override
  String get faqLanguageQuestion => 'How do I change the language?';

  @override
  String get faqLanguageAnswer =>
      'Open the menu, tap Settings, then Language, and choose your language.';

  @override
  String get faqPhotoQuestion => 'How do I delete my profile photo?';

  @override
  String get faqPhotoAnswer =>
      'Open My Profile, tap Remove photo, then tap Save.';

  @override
  String get faqBookingQuestion => 'Can I book a worker now?';

  @override
  String get faqBookingAnswer =>
      'Booking is not available yet. It is coming soon.';

  @override
  String get draftNotice =>
      'This is a draft and may change. If a translation differs from the English text, the English text applies.';

  @override
  String get aboutIntro =>
      'AgriHire connects customers with local wage workers for farm and outdoor jobs.';

  @override
  String get aboutServices =>
      'Services include coconut plucking, grass cutting, farming, harvesting, weeding and planting.';

  @override
  String get aboutStatus =>
      'You can create your profile today. Worker booking and payments are coming soon.';

  @override
  String get termsUseTitle => 'Using AgriHire';

  @override
  String get termsUseBody =>
      'By using AgriHire, you agree to these terms. If you do not agree, please do not use the app.';

  @override
  String get termsAccountTitle => 'Your account';

  @override
  String get termsAccountBody =>
      'You sign in with your mobile number and a one-time password (OTP). Give correct information, keep your phone and OTP safe, and tell us if someone else uses your account.';

  @override
  String get termsServicesTitle => 'Services';

  @override
  String get termsServicesBody =>
      'AgriHire helps customers find local workers. Booking and payments are not available yet. Their terms will be added before they start.';

  @override
  String get termsConductTitle => 'Acceptable use';

  @override
  String get termsConductBody =>
      'Do not use AgriHire for anything illegal, harmful or dishonest. Do not give false details or misuse another person\'s information.';

  @override
  String get termsSuspendTitle => 'Suspension';

  @override
  String get termsSuspendBody =>
      'We may suspend an account that breaks these terms or puts others at risk.';

  @override
  String get termsChangesTitle => 'Changes and law';

  @override
  String get termsChangesBody =>
      'We may update these terms and will show the latest version in the app. These terms are governed by the laws of India.';

  @override
  String get privacyCollectTitle => 'Information we collect';

  @override
  String get privacyCollectBody =>
      'Your mobile number, name, address, state, district, city or village, PIN code and language choice. Email address and profile photo are optional.';

  @override
  String get privacyUseTitle => 'How we use it';

  @override
  String get privacyUseBody =>
      'To sign you in, show your profile, and connect you with local workers when booking becomes available.';

  @override
  String get privacyShareTitle => 'Sharing and service providers';

  @override
  String get privacyShareBody =>
      'We do not sell your personal information. We use Google Firebase for phone sign-in, MongoDB to store data, and Render to host the service.';

  @override
  String get privacyControlTitle => 'Your choices';

  @override
  String get privacyControlBody =>
      'You can edit your details or delete your photo in My Profile. To ask us to delete your account or data, contact AgriHire support.';

  @override
  String get privacyChangesTitle => 'Changes to this policy';

  @override
  String get privacyChangesBody =>
      'We may update this policy and will show the latest version in the app.';

  @override
  String stateName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      's1': 'Jammu And Kashmir',
      's2': 'Himachal Pradesh',
      's3': 'Punjab',
      's4': 'Chandigarh',
      's5': 'Uttarakhand',
      's6': 'Haryana',
      's7': 'Delhi',
      's8': 'Rajasthan',
      's9': 'Uttar Pradesh',
      's10': 'Bihar',
      's11': 'Sikkim',
      's12': 'Arunachal Pradesh',
      's13': 'Nagaland',
      's14': 'Manipur',
      's15': 'Mizoram',
      's16': 'Tripura',
      's17': 'Meghalaya',
      's18': 'Assam',
      's19': 'West Bengal',
      's20': 'Jharkhand',
      's21': 'Odisha',
      's22': 'Chhattisgarh',
      's23': 'Madhya Pradesh',
      's24': 'Gujarat',
      's27': 'Maharashtra',
      's28': 'Andhra Pradesh',
      's29': 'Karnataka',
      's30': 'Goa',
      's31': 'Lakshadweep',
      's32': 'Kerala',
      's33': 'Tamil Nadu',
      's34': 'Puducherry',
      's35': 'Andaman And Nicobar Islands',
      's36': 'Telangana',
      's37': 'Ladakh',
      's38': 'The Dadra And Nagar Haveli And Daman And Diu',
      'other': '',
    });
    return '$_temp0';
  }
}
