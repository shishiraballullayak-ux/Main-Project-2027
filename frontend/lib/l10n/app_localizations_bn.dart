// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get menuMyProfile => 'আমার প্রোফাইল';

  @override
  String get menuBookWorker => 'কর্মী বুক করুন';

  @override
  String get menuMyBooking => 'আমার বুকিং';

  @override
  String get menuBookingHistory => 'আগের বুকিং';

  @override
  String get menuPayments => 'পেমেন্ট ও লেনদেন';

  @override
  String get menuSettings => 'সেটিংস';

  @override
  String get menuLogout => 'লগ আউট';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get settingsHelp => 'সাহায্য ও সহায়তা';

  @override
  String get settingsTerms => 'নিয়ম ও শর্তাবলী';

  @override
  String get settingsPrivacy => 'গোপনীয়তা নীতি';

  @override
  String get settingsAbout => 'AgriHire সম্পর্কে';

  @override
  String get comingSoon => 'এই অংশটি শীঘ্রই আসছে।';

  @override
  String get openMenu => 'মেনু খুলুন';

  @override
  String get customerProfileTooltip => 'গ্রাহকের প্রোফাইল';

  @override
  String get hello => 'নমস্কার';

  @override
  String helloName(String name) {
    return 'নমস্কার, $name';
  }

  @override
  String get homeQuestion => 'আজ আপনার কোন কাজে সাহায্য দরকার?';

  @override
  String get yourAccount => 'আপনার AgriHire অ্যাকাউন্ট';

  @override
  String get exploreServices => 'পরিষেবাগুলি দেখুন';

  @override
  String get serviceCoconut => 'নারকেল পাড়া';

  @override
  String get serviceGrass => 'ঘাস কাটা';

  @override
  String get serviceFarming => 'চাষের কাজ';

  @override
  String get serviceHarvesting => 'ফসল কাটা';

  @override
  String get serviceWeeding => 'আগাছা পরিষ্কার ও রোপণ';

  @override
  String get serviceOther => 'অন্যান্য পরিষেবা';

  @override
  String get homeTagline =>
      'আপনার খামার, আপনার সুবিধামতো। দরকারের সময় ভরসার স্থানীয় সাহায্য খুঁজে নিন।';

  @override
  String get welcome => 'AgriHire-এ স্বাগতম';

  @override
  String welcomeName(String name) {
    return 'AgriHire-এ স্বাগতম, $name';
  }

  @override
  String get setupIntro =>
      'আসুন, আপনার গ্রাহক প্রোফাইল তৈরি করি, যাতে স্থানীয় কর্মীরা আপনার সঙ্গে যোগাযোগ করতে পারেন।';

  @override
  String get getStarted => 'শুরু করুন';

  @override
  String get myProfileTitle => 'আমার প্রোফাইল';

  @override
  String get personalDetails => 'ব্যক্তিগত তথ্য';

  @override
  String get accountNumberLabel => 'AgriHire অ্যাকাউন্ট নম্বর';

  @override
  String get editHint =>
      'এগুলি আপনার সেভ করা তথ্য। যেকোনো ঘর বদলে “সেভ করুন” চাপুন।';

  @override
  String get setupHint =>
      'আপনার গ্রাহক অ্যাকাউন্ট তৈরি শেষ করতে যোগাযোগ ও ঠিকানার তথ্য দিন।';

  @override
  String get choosePhoto => 'প্রোফাইল ছবি বেছে নিন';

  @override
  String get photoOptional => 'প্রোফাইল ছবি (না দিলেও চলবে)';

  @override
  String get removePhoto => 'ছবি সরান';

  @override
  String get photoWillBeDeleted => '“সেভ করুন” চাপলে আপনার ছবি মুছে যাবে।';

  @override
  String get fullName => 'পুরো নাম';

  @override
  String get nameField => 'নাম';

  @override
  String get emailOptional => 'ইমেল ঠিকানা (না দিলেও চলবে)';

  @override
  String get verifiedMobile => 'যাচাই করা মোবাইল নম্বর';

  @override
  String get verifiedUnavailable => 'যাচাই করা নম্বর পাওয়া যাচ্ছে না';

  @override
  String get stateLabel => 'রাজ্য / কেন্দ্রশাসিত অঞ্চল';

  @override
  String get stateField => 'রাজ্য';

  @override
  String get districtLabel => 'জেলা';

  @override
  String get localityLabel => 'শহর / নগর / গ্রাম';

  @override
  String get locationSource =>
      'জায়গার তালিকা: ভারত সরকারের Local Government Directory (LGD), Jal Jeevan Mission এবং GeoNames (CC BY 4.0)।';

  @override
  String get addressLabel => 'ঠিকানা (সঠিক অবস্থান)';

  @override
  String get addressField => 'ঠিকানা';

  @override
  String get pinCode => 'PIN কোড';

  @override
  String get save => 'সেভ করুন';

  @override
  String get saveAndContinue => 'সেভ করে এগিয়ে যান';

  @override
  String get profileSaved => 'প্রোফাইল সেভ হয়েছে।';

  @override
  String requiredField(String field) {
    return 'অনুগ্রহ করে $field দিন।';
  }

  @override
  String maxLengthField(String field, int max) {
    return '$field $maxটি অক্ষরের বেশি হওয়া চলবে না।';
  }

  @override
  String get invalidEmail => 'সঠিক ইমেল ঠিকানা দিন।';

  @override
  String get invalidPin => 'PIN কোডে ঠিক ৬টি সংখ্যা থাকতে হবে।';

  @override
  String get completeRequired =>
      'এগিয়ে যাওয়ার আগে অনুগ্রহ করে সব দরকারি ঘর পূরণ করুন।';

  @override
  String get photoTypeError => 'একটি JPG, PNG বা WebP ছবি বেছে নিন।';

  @override
  String get photoTooLarge => 'ছবিটি খুব বড়। একটি ছোট ছবি বেছে নিন।';

  @override
  String get photoAccessUnavailable =>
      'ছবি নেওয়া যাচ্ছে না। আপনি ছবি ছাড়াই এগিয়ে যেতে পারেন।';

  @override
  String get signInRefreshFailed =>
      'আপনার সাইন-ইন নতুন করে যাচাই করা যায়নি। ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।';

  @override
  String get locationLoadError =>
      'জায়গার তথ্য লোড করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get selectState => 'রাজ্য বা কেন্দ্রশাসিত অঞ্চল বেছে নিন';

  @override
  String get selectDistrict => 'জেলা বেছে নিন';

  @override
  String get selectLocality => 'শহর, নগর বা গ্রাম বেছে নিন';

  @override
  String get search => 'খুঁজুন';

  @override
  String useTyped(String value) {
    return '\"$value\" ব্যবহার করুন';
  }

  @override
  String get notInList => 'তালিকায় নেই? নিজে লিখে দিন।';

  @override
  String get noMatches => 'কিছু পাওয়া যায়নি।';

  @override
  String get cityTown => 'শহর / নগর';

  @override
  String get villagePanchayat => 'গ্রাম / পঞ্চায়েত';

  @override
  String get hamletLocality => 'পাড়া / এলাকা';

  @override
  String get errorNetwork =>
      'AgriHire-এর সঙ্গে সংযোগ করা যায়নি। ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।';

  @override
  String get errorTimeout =>
      'সার্ভার থেকে উত্তর আসতে বেশি সময় লাগছে। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get errorInvalidResponse =>
      'AgriHire থেকে সঠিক উত্তর পাওয়া যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get errorSessionExpired =>
      'আপনার সাইন-ইনের মেয়াদ শেষ হয়েছে। অনুগ্রহ করে আবার সাইন ইন করুন।';

  @override
  String get errorSuspended => 'এই গ্রাহক অ্যাকাউন্টটি স্থগিত করা হয়েছে।';

  @override
  String get errorStateUnavailable => 'AgriHire এই রাজ্যে এখনও উপলব্ধ নয়।';

  @override
  String get accountOnHold =>
      'আপনার অ্যাকাউন্টটি হোল্ডে আছে। আপনি দেখতে পারবেন, কিন্তু পরিবর্তন করতে পারবেন না। AgriHire সহায়তায় যোগাযোগ করুন।';

  @override
  String get errorInvalidDetails =>
      'কিছু তথ্য সঠিক নয়। দেখে নিয়ে আবার চেষ্টা করুন।';

  @override
  String get errorGeneric =>
      'কিছু একটা সমস্যা হয়েছে। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get languageHint =>
      'আপনার বেছে নেওয়া ভাষা আপনার অ্যাকাউন্টে সেভ থাকবে।';

  @override
  String get languageSaved => 'ভাষা বদলানো হয়েছে।';

  @override
  String get helpContactTitle => 'আমাদের সঙ্গে যোগাযোগ করুন';

  @override
  String get helpContactPending =>
      'সহায়তার জন্য যোগাযোগের তথ্য শীঘ্রই যোগ করা হবে।';

  @override
  String get helpPhone => 'ফোন';

  @override
  String get helpEmail => 'ইমেল';

  @override
  String get helpHours => 'কাজের সময়';

  @override
  String get comingSoonShort => 'শীঘ্রই আসছে';

  @override
  String get helpFaqTitle => 'সাধারণ প্রশ্ন';

  @override
  String get faqProfileQuestion => 'আমার প্রোফাইল কীভাবে বদলাব?';

  @override
  String get faqProfileAnswer =>
      'মেনু খুলুন, “আমার প্রোফাইল” চাপুন, তথ্য বদলান এবং “সেভ করুন” চাপুন।';

  @override
  String get faqLanguageQuestion => 'ভাষা কীভাবে বদলাব?';

  @override
  String get faqLanguageAnswer =>
      'মেনু খুলুন, “সেটিংস” চাপুন, তারপর “ভাষা” চাপুন এবং আপনার ভাষা বেছে নিন।';

  @override
  String get faqPhotoQuestion => 'আমার প্রোফাইল ছবি কীভাবে মুছব?';

  @override
  String get faqPhotoAnswer =>
      '“আমার প্রোফাইল” খুলুন, “ছবি সরান” চাপুন, তারপর “সেভ করুন” চাপুন।';

  @override
  String get faqBookingQuestion => 'আমি কি এখন কর্মী বুক করতে পারি?';

  @override
  String get faqBookingAnswer => 'বুকিং এখনও চালু হয়নি। শীঘ্রই আসছে।';

  @override
  String get draftNotice =>
      'এটি একটি খসড়া এবং বদলাতে পারে। অনুবাদের সঙ্গে ইংরেজি লেখার কোনো অমিল থাকলে ইংরেজি লেখাটিই প্রযোজ্য হবে।';

  @override
  String get aboutIntro =>
      'AgriHire চাষের ও বাইরের কাজের জন্য গ্রাহকদের স্থানীয় দিনমজুরদের সঙ্গে যুক্ত করে।';

  @override
  String get aboutServices =>
      'পরিষেবার মধ্যে রয়েছে নারকেল পাড়া, ঘাস কাটা, চাষের কাজ, ফসল কাটা, আগাছা পরিষ্কার ও রোপণ।';

  @override
  String get aboutStatus =>
      'আপনি আজই আপনার প্রোফাইল তৈরি করতে পারেন। কর্মী বুকিং ও পেমেন্ট শীঘ্রই আসছে।';

  @override
  String get termsUseTitle => 'AgriHire ব্যবহার';

  @override
  String get termsUseBody =>
      'AgriHire ব্যবহার করলে আপনি এই শর্তগুলিতে সম্মত হচ্ছেন। সম্মত না হলে অনুগ্রহ করে অ্যাপটি ব্যবহার করবেন না।';

  @override
  String get termsAccountTitle => 'আপনার অ্যাকাউন্ট';

  @override
  String get termsAccountBody =>
      'আপনি আপনার মোবাইল নম্বর ও একবার ব্যবহারের পাসওয়ার্ড (OTP) দিয়ে সাইন ইন করেন। সঠিক তথ্য দিন, আপনার ফোন ও OTP সুরক্ষিত রাখুন এবং অন্য কেউ আপনার অ্যাকাউন্ট ব্যবহার করলে আমাদের জানান।';

  @override
  String get termsServicesTitle => 'পরিষেবা';

  @override
  String get termsServicesBody =>
      'AgriHire গ্রাহকদের স্থানীয় কর্মী খুঁজে পেতে সাহায্য করে। বুকিং ও পেমেন্ট এখনও চালু হয়নি। চালু হওয়ার আগে সেগুলির শর্ত যোগ করা হবে।';

  @override
  String get termsConductTitle => 'সঠিক ব্যবহার';

  @override
  String get termsConductBody =>
      'কোনো বেআইনি, ক্ষতিকর বা অসৎ কাজে AgriHire ব্যবহার করবেন না। মিথ্যা তথ্য দেবেন না বা অন্যের তথ্যের অপব্যবহার করবেন না।';

  @override
  String get termsSuspendTitle => 'অ্যাকাউন্ট স্থগিত করা';

  @override
  String get termsSuspendBody =>
      'কোনো অ্যাকাউন্ট এই শর্ত ভাঙলে বা অন্যদের ঝুঁকিতে ফেললে আমরা সেটি স্থগিত করতে পারি।';

  @override
  String get termsChangesTitle => 'পরিবর্তন ও আইন';

  @override
  String get termsChangesBody =>
      'আমরা এই শর্তগুলি বদলাতে পারি এবং সর্বশেষ সংস্করণ অ্যাপে দেখাব। এই শর্তগুলি ভারতের আইন অনুযায়ী পরিচালিত হবে।';

  @override
  String get privacyCollectTitle => 'আমরা যে তথ্য সংগ্রহ করি';

  @override
  String get privacyCollectBody =>
      'আপনার মোবাইল নম্বর, নাম, ঠিকানা, রাজ্য, জেলা, শহর বা গ্রাম, PIN কোড ও পছন্দের ভাষা। ইমেল ঠিকানা ও প্রোফাইল ছবি দেওয়া ঐচ্ছিক।';

  @override
  String get privacyUseTitle => 'আমরা কীভাবে তা ব্যবহার করি';

  @override
  String get privacyUseBody =>
      'আপনাকে সাইন ইন করাতে, আপনার প্রোফাইল দেখাতে এবং বুকিং চালু হলে স্থানীয় কর্মীদের সঙ্গে আপনাকে যুক্ত করতে।';

  @override
  String get privacyShareTitle => 'তথ্য ভাগ করা ও পরিষেবা প্রদানকারী';

  @override
  String get privacyShareBody =>
      'আমরা আপনার ব্যক্তিগত তথ্য বিক্রি করি না। ফোন দিয়ে সাইন-ইনের জন্য Google Firebase, তথ্য রাখার জন্য MongoDB এবং পরিষেবা চালানোর জন্য Render ব্যবহার করি।';

  @override
  String get privacyControlTitle => 'আপনার পছন্দ';

  @override
  String get privacyControlBody =>
      'আপনি “আমার প্রোফাইল”-এ গিয়ে আপনার তথ্য বদলাতে বা ছবি মুছতে পারেন। আপনার অ্যাকাউন্ট বা তথ্য মুছে ফেলতে বলতে হলে AgriHire সহায়তার সঙ্গে যোগাযোগ করুন।';

  @override
  String get privacyChangesTitle => 'এই নীতিতে পরিবর্তন';

  @override
  String get privacyChangesBody =>
      'আমরা এই নীতি বদলাতে পারি এবং সর্বশেষ সংস্করণ অ্যাপে দেখাব।';

  @override
  String stateName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      's1': 'জম্মু ও কাশ্মীর',
      's2': 'হিমাচল প্রদেশ',
      's3': 'পাঞ্জাব',
      's4': 'চণ্ডীগড়',
      's5': 'উত্তরাখণ্ড',
      's6': 'হরিয়ানা',
      's7': 'দিল্লি',
      's8': 'রাজস্থান',
      's9': 'উত্তর প্রদেশ',
      's10': 'বিহার',
      's11': 'সিকিম',
      's12': 'অরুণাচল প্রদেশ',
      's13': 'নাগাল্যান্ড',
      's14': 'মণিপুর',
      's15': 'মিজোরাম',
      's16': 'ত্রিপুরা',
      's17': 'মেঘালয়',
      's18': 'আসাম',
      's19': 'পশ্চিমবঙ্গ',
      's20': 'ঝাড়খণ্ড',
      's21': 'ওড়িশা',
      's22': 'ছত্তিশগড়',
      's23': 'মধ্যপ্রদেশ',
      's24': 'গুজরাট',
      's27': 'মহারাষ্ট্র',
      's28': 'অন্ধ্রপ্রদেশ',
      's29': 'কর্ণাটক',
      's30': 'গোয়া',
      's31': 'লাক্ষাদ্বীপ',
      's32': 'কেরল',
      's33': 'তামিলনাড়ু',
      's34': 'পুদুচেরি',
      's35': 'আন্দামান ও নিকোবর দ্বীপপুঞ্জ',
      's36': 'তেলেঙ্গানা',
      's37': 'লাদাখ',
      's38': 'দাদরা ও নগর হাভেলি এবং দমন ও দিউ',
      'other': '',
    });
    return '$_temp0';
  }
}
