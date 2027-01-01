// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get menuMyProfile => 'میری پروفائل';

  @override
  String get menuBookWorker => 'مزدور بُک کریں';

  @override
  String get menuMyBooking => 'میری بکنگ';

  @override
  String get menuBookingHistory => 'پرانی بکنگ';

  @override
  String get menuPayments => 'ادائیگی اور لین دین';

  @override
  String get menuSettings => 'ترتیبات';

  @override
  String get menuLogout => 'لاگ آؤٹ';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get settingsHelp => 'مدد اور معاونت';

  @override
  String get settingsTerms => 'شرائط و ضوابط';

  @override
  String get settingsPrivacy => 'رازداری کی پالیسی';

  @override
  String get settingsAbout => 'AgriHire کے بارے میں';

  @override
  String get comingSoon => 'یہ حصہ جلد آ رہا ہے۔';

  @override
  String get openMenu => 'مینو کھولیں';

  @override
  String get customerProfileTooltip => 'گاہک کی پروفائل';

  @override
  String get hello => 'آداب';

  @override
  String helloName(String name) {
    return 'آداب، $name';
  }

  @override
  String get homeQuestion => 'آج آپ کو کس کام میں مدد چاہیے؟';

  @override
  String get yourAccount => 'آپ کا AgriHire اکاؤنٹ';

  @override
  String get exploreServices => 'خدمات دیکھیں';

  @override
  String get serviceCoconut => 'ناریل توڑنا';

  @override
  String get serviceGrass => 'گھاس کاٹنا';

  @override
  String get serviceFarming => 'کھیتی باڑی';

  @override
  String get serviceHarvesting => 'فصل کی کٹائی';

  @override
  String get serviceWeeding => 'نرائی اور پودے لگانا';

  @override
  String get serviceOther => 'دیگر خدمات';

  @override
  String get homeTagline =>
      'آپ کا کھیت، آپ کی سہولت۔ ضرورت کے وقت بھروسے مند مقامی مدد پائیں۔';

  @override
  String get welcome => 'AgriHire میں خوش آمدید';

  @override
  String welcomeName(String name) {
    return 'AgriHire میں خوش آمدید، $name';
  }

  @override
  String get setupIntro =>
      'آئیے آپ کی گاہک پروفائل بناتے ہیں تاکہ مقامی مزدور آپ سے رابطہ کر سکیں۔';

  @override
  String get getStarted => 'شروع کریں';

  @override
  String get myProfileTitle => 'میری پروفائل';

  @override
  String get personalDetails => 'ذاتی تفصیلات';

  @override
  String get accountNumberLabel => 'AgriHire اکاؤنٹ نمبر';

  @override
  String get editHint =>
      'یہ آپ کی محفوظ تفصیلات ہیں۔ کوئی بھی خانہ بدلیں اور \'محفوظ کریں\' دبائیں۔';

  @override
  String get setupHint =>
      'اپنا گاہک اکاؤنٹ مکمل کرنے کے لیے رابطے اور پتے کی تفصیلات درج کریں۔';

  @override
  String get choosePhoto => 'پروفائل تصویر منتخب کریں';

  @override
  String get photoOptional => 'پروفائل تصویر (اختیاری)';

  @override
  String get removePhoto => 'تصویر ہٹائیں';

  @override
  String get photoWillBeDeleted =>
      '\'محفوظ کریں\' دبانے پر آپ کی تصویر حذف ہو جائے گی۔';

  @override
  String get fullName => 'پورا نام';

  @override
  String get nameField => 'نام';

  @override
  String get emailOptional => 'ای میل پتہ (اختیاری)';

  @override
  String get verifiedMobile => 'تصدیق شدہ موبائل نمبر';

  @override
  String get verifiedUnavailable => 'تصدیق شدہ نمبر دستیاب نہیں';

  @override
  String get stateLabel => 'ریاست / مرکز کے زیر انتظام علاقہ';

  @override
  String get stateField => 'ریاست';

  @override
  String get districtLabel => 'ضلع';

  @override
  String get localityLabel => 'شہر / قصبہ / گاؤں';

  @override
  String get locationSource =>
      'مقامات کی فہرست: حکومت ہند کی لوکل گورنمنٹ ڈائرکٹری (LGD)، Jal Jeevan Mission اور GeoNames (CC BY 4.0)۔';

  @override
  String get addressLabel => 'پتہ (صحیح مقام)';

  @override
  String get addressField => 'پتہ';

  @override
  String get pinCode => 'PIN کوڈ';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get saveAndContinue => 'محفوظ کر کے آگے بڑھیں';

  @override
  String get profileSaved => 'پروفائل محفوظ ہو گئی۔';

  @override
  String requiredField(String field) {
    return '$field درج کرنا ضروری ہے۔';
  }

  @override
  String maxLengthField(String field, int max) {
    return '$field میں زیادہ سے زیادہ $max حروف ہو سکتے ہیں۔';
  }

  @override
  String get invalidEmail => 'درست ای میل پتہ درج کریں۔';

  @override
  String get invalidPin => 'PIN کوڈ میں پورے 6 ہندسے ہونے چاہئیں۔';

  @override
  String get completeRequired => 'آگے بڑھنے سے پہلے تمام ضروری خانے بھریں۔';

  @override
  String get photoTypeError => 'JPG، PNG یا WebP تصویر منتخب کریں۔';

  @override
  String get photoTooLarge =>
      'یہ تصویر بہت بڑی ہے۔ کوئی چھوٹی تصویر منتخب کریں۔';

  @override
  String get photoAccessUnavailable =>
      'تصاویر تک رسائی دستیاب نہیں۔ آپ تصویر کے بغیر بھی آگے بڑھ سکتے ہیں۔';

  @override
  String get signInRefreshFailed =>
      'آپ کا سائن اِن تازہ نہیں ہو سکا۔ اپنا انٹرنیٹ کنکشن دیکھیں اور دوبارہ کوشش کریں۔';

  @override
  String get locationLoadError =>
      'مقامات کی معلومات لوڈ نہیں ہو سکیں۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get selectState => 'ریاست یا مرکز کے زیر انتظام علاقہ منتخب کریں';

  @override
  String get selectDistrict => 'ضلع منتخب کریں';

  @override
  String get selectLocality => 'شہر، قصبہ یا گاؤں منتخب کریں';

  @override
  String get search => 'تلاش کریں';

  @override
  String useTyped(String value) {
    return '\"$value\" استعمال کریں';
  }

  @override
  String get notInList => 'فہرست میں نہیں ہے؟ خود لکھیں۔';

  @override
  String get noMatches => 'کوئی نتیجہ نہیں ملا۔';

  @override
  String get cityTown => 'شہر / قصبہ';

  @override
  String get villagePanchayat => 'گاؤں / پنچایت';

  @override
  String get hamletLocality => 'بستی / محلہ';

  @override
  String get errorNetwork =>
      'AgriHire سے رابطہ نہیں ہو سکا۔ اپنا انٹرنیٹ کنکشن دیکھیں اور دوبارہ کوشش کریں۔';

  @override
  String get errorTimeout =>
      'سرور جواب دینے میں بہت دیر لگا رہا ہے۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get errorInvalidResponse =>
      'AgriHire سے درست جواب نہیں ملا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get errorSessionExpired =>
      'آپ کے سائن اِن کی مدت ختم ہو گئی ہے۔ براہ کرم دوبارہ سائن اِن کریں۔';

  @override
  String get errorSuspended => 'یہ گاہک اکاؤنٹ معطل ہے۔';

  @override
  String get errorStateUnavailable =>
      'AgriHire ابھی اس ریاست میں دستیاب نہیں ہے۔';

  @override
  String get accountOnHold =>
      'آپ کا اکاؤنٹ ہولڈ پر ہے۔ آپ دیکھ سکتے ہیں، مگر تبدیلی نہیں کر سکتے۔ AgriHire سپورٹ سے رابطہ کریں۔';

  @override
  String get errorInvalidDetails =>
      'کچھ تفصیلات درست نہیں ہیں۔ انہیں جانچ کر دوبارہ کوشش کریں۔';

  @override
  String get errorGeneric => 'کچھ گڑبڑ ہو گئی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get languageHint =>
      'آپ جو زبان منتخب کرتے ہیں وہ آپ کے اکاؤنٹ میں محفوظ ہو جاتی ہے۔';

  @override
  String get languageSaved => 'زبان بدل دی گئی۔';

  @override
  String get helpContactTitle => 'ہم سے رابطہ کریں';

  @override
  String get helpContactPending =>
      'مدد کے لیے رابطے کی تفصیلات جلد شامل کی جائیں گی۔';

  @override
  String get helpPhone => 'فون';

  @override
  String get helpEmail => 'ای میل';

  @override
  String get helpHours => 'کام کے اوقات';

  @override
  String get comingSoonShort => 'جلد آ رہا ہے';

  @override
  String get helpFaqTitle => 'عام سوالات';

  @override
  String get faqProfileQuestion => 'میں اپنی پروفائل کیسے بدلوں؟';

  @override
  String get faqProfileAnswer =>
      'مینو کھولیں، \'میری پروفائل\' دبائیں، اپنی تفصیلات بدلیں اور \'محفوظ کریں\' دبائیں۔';

  @override
  String get faqLanguageQuestion => 'میں زبان کیسے بدلوں؟';

  @override
  String get faqLanguageAnswer =>
      'مینو کھولیں، \'ترتیبات\' دبائیں، پھر \'زبان\' دبا کر اپنی زبان منتخب کریں۔';

  @override
  String get faqPhotoQuestion => 'میں اپنی پروفائل تصویر کیسے حذف کروں؟';

  @override
  String get faqPhotoAnswer =>
      '\'میری پروفائل\' کھولیں، \'تصویر ہٹائیں\' دبائیں، پھر \'محفوظ کریں\' دبائیں۔';

  @override
  String get faqBookingQuestion => 'کیا میں ابھی مزدور بُک کر سکتا ہوں؟';

  @override
  String get faqBookingAnswer => 'بکنگ ابھی دستیاب نہیں ہے۔ یہ جلد آ رہی ہے۔';

  @override
  String get draftNotice =>
      'یہ ایک مسودہ ہے اور اس میں تبدیلی ہو سکتی ہے۔ اگر ترجمہ انگریزی متن سے مختلف ہو تو انگریزی متن لاگو ہوگا۔';

  @override
  String get aboutIntro =>
      'AgriHire کھیت اور باہر کے کاموں کے لیے گاہکوں کو مقامی دہاڑی مزدوروں سے جوڑتا ہے۔';

  @override
  String get aboutServices =>
      'خدمات میں ناریل توڑنا، گھاس کاٹنا، کھیتی باڑی، فصل کی کٹائی، نرائی اور پودے لگانا شامل ہیں۔';

  @override
  String get aboutStatus =>
      'آپ آج ہی اپنی پروفائل بنا سکتے ہیں۔ مزدور کی بکنگ اور ادائیگی جلد آ رہی ہے۔';

  @override
  String get termsUseTitle => 'AgriHire کا استعمال';

  @override
  String get termsUseBody =>
      'AgriHire استعمال کر کے آپ ان شرائط سے اتفاق کرتے ہیں۔ اگر آپ متفق نہیں ہیں تو براہ کرم ایپ استعمال نہ کریں۔';

  @override
  String get termsAccountTitle => 'آپ کا اکاؤنٹ';

  @override
  String get termsAccountBody =>
      'آپ اپنے موبائل نمبر اور ایک بار استعمال ہونے والے پاس ورڈ (OTP) سے سائن اِن کرتے ہیں۔ صحیح معلومات دیں، اپنا فون اور OTP محفوظ رکھیں، اور اگر کوئی دوسرا آپ کا اکاؤنٹ استعمال کرے تو ہمیں بتائیں۔';

  @override
  String get termsServicesTitle => 'خدمات';

  @override
  String get termsServicesBody =>
      'AgriHire گاہکوں کو مقامی مزدور تلاش کرنے میں مدد دیتا ہے۔ بکنگ اور ادائیگی ابھی دستیاب نہیں ہیں۔ ان کے شروع ہونے سے پہلے ان کی شرائط شامل کی جائیں گی۔';

  @override
  String get termsConductTitle => 'مناسب استعمال';

  @override
  String get termsConductBody =>
      'AgriHire کو کسی غیر قانونی، نقصان دہ یا بے ایمانی کے کام کے لیے استعمال نہ کریں۔ جھوٹی تفصیلات نہ دیں اور کسی دوسرے کی معلومات کا غلط استعمال نہ کریں۔';

  @override
  String get termsSuspendTitle => 'اکاؤنٹ کی معطلی';

  @override
  String get termsSuspendBody =>
      'جو اکاؤنٹ ان شرائط کی خلاف ورزی کرے یا دوسروں کو خطرے میں ڈالے، ہم اسے معطل کر سکتے ہیں۔';

  @override
  String get termsChangesTitle => 'تبدیلیاں اور قانون';

  @override
  String get termsChangesBody =>
      'ہم ان شرائط میں تبدیلی کر سکتے ہیں اور تازہ ترین نسخہ ایپ میں دکھائیں گے۔ ان شرائط پر ہندوستان کے قوانین لاگو ہوتے ہیں۔';

  @override
  String get privacyCollectTitle => 'ہم کون سی معلومات جمع کرتے ہیں';

  @override
  String get privacyCollectBody =>
      'آپ کا موبائل نمبر، نام، پتہ، ریاست، ضلع، شہر یا گاؤں، PIN کوڈ اور پسند کی زبان۔ ای میل پتہ اور پروفائل تصویر اختیاری ہیں۔';

  @override
  String get privacyUseTitle => 'ہم اسے کیسے استعمال کرتے ہیں';

  @override
  String get privacyUseBody =>
      'آپ کو سائن اِن کرانے، آپ کی پروفائل دکھانے، اور بکنگ شروع ہونے پر آپ کو مقامی مزدوروں سے جوڑنے کے لیے۔';

  @override
  String get privacyShareTitle => 'معلومات کا اشتراک اور خدمت فراہم کنندگان';

  @override
  String get privacyShareBody =>
      'ہم آپ کی ذاتی معلومات فروخت نہیں کرتے۔ ہم فون سائن اِن کے لیے Google Firebase، ڈیٹا محفوظ رکھنے کے لیے MongoDB، اور سروس چلانے کے لیے Render استعمال کرتے ہیں۔';

  @override
  String get privacyControlTitle => 'آپ کے اختیارات';

  @override
  String get privacyControlBody =>
      'آپ \'میری پروفائل\' میں اپنی تفصیلات بدل سکتے ہیں یا تصویر حذف کر سکتے ہیں۔ اپنا اکاؤنٹ یا ڈیٹا حذف کروانے کے لیے AgriHire کی مدد ٹیم سے رابطہ کریں۔';

  @override
  String get privacyChangesTitle => 'اس پالیسی میں تبدیلیاں';

  @override
  String get privacyChangesBody =>
      'ہم اس پالیسی میں تبدیلی کر سکتے ہیں اور تازہ ترین نسخہ ایپ میں دکھائیں گے۔';

  @override
  String stateName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      's1': 'جموں و کشمیر',
      's2': 'ہماچل پردیش',
      's3': 'پنجاب',
      's4': 'چنڈی گڑھ',
      's5': 'اتراکھنڈ',
      's6': 'ہریانہ',
      's7': 'دہلی',
      's8': 'راجستھان',
      's9': 'اتر پردیش',
      's10': 'بہار',
      's11': 'سکم',
      's12': 'اروناچل پردیش',
      's13': 'ناگالینڈ',
      's14': 'منی پور',
      's15': 'میزورم',
      's16': 'تریپورہ',
      's17': 'میگھالیہ',
      's18': 'آسام',
      's19': 'مغربی بنگال',
      's20': 'جھارکھنڈ',
      's21': 'اڈیشہ',
      's22': 'چھتیس گڑھ',
      's23': 'مدھیہ پردیش',
      's24': 'گجرات',
      's27': 'مہاراشٹر',
      's28': 'آندھرا پردیش',
      's29': 'کرناٹک',
      's30': 'گوا',
      's31': 'لکشدیپ',
      's32': 'کیرالہ',
      's33': 'تمل ناڈو',
      's34': 'پڈوچیری',
      's35': 'انڈمان اور نکوبار جزائر',
      's36': 'تلنگانہ',
      's37': 'لداخ',
      's38': 'دادرا اور نگر حویلی اور دمن اور دیو',
      'other': '',
    });
    return '$_temp0';
  }
}
