// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get menuMyProfile => 'என் சுயவிவரம்';

  @override
  String get menuBookWorker => 'தொழிலாளரை முன்பதிவு செய்';

  @override
  String get menuMyBooking => 'என் முன்பதிவு';

  @override
  String get menuBookingHistory => 'முன்பதிவு வரலாறு';

  @override
  String get menuPayments => 'கட்டணம் மற்றும் பரிவர்த்தனை';

  @override
  String get menuSettings => 'அமைப்புகள்';

  @override
  String get menuLogout => 'வெளியேறு';

  @override
  String get settingsLanguage => 'மொழி';

  @override
  String get settingsHelp => 'உதவி மற்றும் ஆதரவு';

  @override
  String get settingsTerms => 'விதிமுறைகள் மற்றும் நிபந்தனைகள்';

  @override
  String get settingsPrivacy => 'தனியுரிமைக் கொள்கை';

  @override
  String get settingsAbout => 'AgriHire பற்றி';

  @override
  String get comingSoon => 'இந்தப் பகுதி விரைவில் வரும்.';

  @override
  String get openMenu => 'பட்டியலைத் திற';

  @override
  String get customerProfileTooltip => 'வாடிக்கையாளர் சுயவிவரம்';

  @override
  String get hello => 'வணக்கம்';

  @override
  String helloName(String name) {
    return 'வணக்கம், $name';
  }

  @override
  String get homeQuestion => 'இன்று உங்களுக்கு என்ன உதவி வேண்டும்?';

  @override
  String get yourAccount => 'உங்கள் AGRIHIRE கணக்கு';

  @override
  String get exploreServices => 'சேவைகளைப் பாருங்கள்';

  @override
  String get serviceCoconut => 'தேங்காய் பறித்தல்';

  @override
  String get serviceGrass => 'புல் வெட்டுதல்';

  @override
  String get serviceFarming => 'விவசாய வேலை';

  @override
  String get serviceHarvesting => 'அறுவடை';

  @override
  String get serviceWeeding => 'களை எடுத்தல் மற்றும் நடவு';

  @override
  String get serviceOther => 'மற்ற சேவைகள்';

  @override
  String get homeTagline =>
      'உங்கள் நிலம், உங்கள் வசதி. தேவைப்படும்போது நம்பகமான உள்ளூர் உதவியைப் பெறுங்கள்.';

  @override
  String get welcome => 'AgriHire-க்கு வரவேற்கிறோம்';

  @override
  String welcomeName(String name) {
    return 'AgriHire-க்கு வரவேற்கிறோம், $name';
  }

  @override
  String get setupIntro =>
      'உள்ளூர் தொழிலாளர்கள் உங்களைத் தொடர்புகொள்ள, உங்கள் வாடிக்கையாளர் சுயவிவரத்தை அமைப்போம்.';

  @override
  String get getStarted => 'தொடங்குங்கள்';

  @override
  String get myProfileTitle => 'என் சுயவிவரம்';

  @override
  String get personalDetails => 'தனிப்பட்ட விவரங்கள்';

  @override
  String get accountNumberLabel => 'AGRIHIRE கணக்கு எண்';

  @override
  String get editHint =>
      'இவை நீங்கள் சேமித்த விவரங்கள். எதையும் மாற்றிவிட்டு, சேமி என்பதைத் தட்டுங்கள்.';

  @override
  String get setupHint =>
      'உங்கள் வாடிக்கையாளர் கணக்கை முழுமையாக அமைக்க, தொடர்பு மற்றும் முகவரி விவரங்களைச் சேர்க்கவும்.';

  @override
  String get choosePhoto => 'சுயவிவரப் படத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get photoOptional => 'சுயவிவரப் படம் (விரும்பினால்)';

  @override
  String get removePhoto => 'படத்தை நீக்கு';

  @override
  String get photoWillBeDeleted =>
      'நீங்கள் சேமி என்பதைத் தட்டியதும் உங்கள் படம் நீக்கப்படும்.';

  @override
  String get fullName => 'முழுப் பெயர்';

  @override
  String get nameField => 'பெயர்';

  @override
  String get emailOptional => 'மின்னஞ்சல் முகவரி (விரும்பினால்)';

  @override
  String get verifiedMobile => 'சரிபார்க்கப்பட்ட கைபேசி எண்';

  @override
  String get verifiedUnavailable => 'சரிபார்க்கப்பட்ட எண் கிடைக்கவில்லை';

  @override
  String get stateLabel => 'மாநிலம் / யூனியன் பிரதேசம்';

  @override
  String get stateField => 'மாநிலம்';

  @override
  String get districtLabel => 'மாவட்டம்';

  @override
  String get localityLabel => 'நகரம் / ஊர் / கிராமம்';

  @override
  String get locationSource =>
      'இடங்களின் பட்டியல்: இந்திய அரசின் உள்ளாட்சி அடைவு (LGD), Jal Jeevan Mission மற்றும் GeoNames (CC BY 4.0).';

  @override
  String get addressLabel => 'முகவரி (சரியான இடம்)';

  @override
  String get addressField => 'முகவரி';

  @override
  String get pinCode => 'PIN குறியீடு';

  @override
  String get save => 'சேமி';

  @override
  String get saveAndContinue => 'சேமித்துத் தொடரவும்';

  @override
  String get profileSaved => 'சுயவிவரம் சேமிக்கப்பட்டது.';

  @override
  String requiredField(String field) {
    return '$field கட்டாயம் தேவை.';
  }

  @override
  String maxLengthField(String field, int max) {
    return '$field $max எழுத்துகளுக்குள் இருக்க வேண்டும்.';
  }

  @override
  String get invalidEmail => 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்.';

  @override
  String get invalidPin =>
      'PIN குறியீட்டில் சரியாக 6 இலக்கங்கள் இருக்க வேண்டும்.';

  @override
  String get completeRequired =>
      'தொடர்வதற்கு முன், தேவையான எல்லா விவரங்களையும் நிரப்பவும்.';

  @override
  String get photoTypeError =>
      'JPG, PNG அல்லது WebP படத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get photoTooLarge =>
      'இந்தப் படம் மிகப் பெரியது. சிறிய படத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get photoAccessUnavailable =>
      'படங்களை அணுக முடியவில்லை. படம் இல்லாமலும் நீங்கள் தொடரலாம்.';

  @override
  String get signInRefreshFailed =>
      'உங்கள் உள்நுழைவைப் புதுப்பிக்க முடியவில்லை. இணைய இணைப்பைச் சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get locationLoadError =>
      'இட விவரங்களை ஏற்ற முடியவில்லை. மீண்டும் முயலவும்.';

  @override
  String get retry => 'மீண்டும் முயல்';

  @override
  String get selectState =>
      'மாநிலம் அல்லது யூனியன் பிரதேசத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get selectDistrict => 'மாவட்டத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get selectLocality =>
      'நகரம், ஊர் அல்லது கிராமத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get search => 'தேடு';

  @override
  String useTyped(String value) {
    return '\"$value\" என்பதைப் பயன்படுத்து';
  }

  @override
  String get notInList => 'பட்டியலில் இல்லையா? நீங்களே உள்ளிடுங்கள்.';

  @override
  String get noMatches => 'பொருத்தமானவை எதுவும் இல்லை.';

  @override
  String get cityTown => 'நகரம் / ஊர்';

  @override
  String get villagePanchayat => 'கிராமம் / ஊராட்சி';

  @override
  String get hamletLocality => 'குக்கிராமம் / பகுதி';

  @override
  String get errorNetwork =>
      'AgriHire-ஐத் தொடர்புகொள்ள முடியவில்லை. இணைய இணைப்பைச் சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get errorTimeout =>
      'சர்வர் பதிலளிக்க அதிக நேரம் எடுக்கிறது. மீண்டும் முயலவும்.';

  @override
  String get errorInvalidResponse =>
      'AgriHire-இடமிருந்து சரியான பதில் வரவில்லை. மீண்டும் முயலவும்.';

  @override
  String get errorSessionExpired =>
      'உங்கள் உள்நுழைவுக் காலம் முடிந்துவிட்டது. மீண்டும் உள்நுழையவும்.';

  @override
  String get errorSuspended =>
      'இந்த வாடிக்கையாளர் கணக்கு தற்காலிகமாக நிறுத்தப்பட்டுள்ளது.';

  @override
  String get errorStateUnavailable =>
      'AgriHire இந்த மாநிலத்தில் இன்னும் கிடைக்கவில்லை.';

  @override
  String get accountOnHold =>
      'உங்கள் கணக்கு நிறுத்தி வைக்கப்பட்டுள்ளது. பார்க்கலாம், ஆனால் மாற்றங்கள் செய்ய முடியாது. AgriHire உதவியைத் தொடர்பு கொள்ளவும்.';

  @override
  String get errorInvalidDetails =>
      'சில விவரங்கள் சரியாக இல்லை. சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get errorGeneric => 'ஏதோ தவறு நடந்துவிட்டது. மீண்டும் முயலவும்.';

  @override
  String get languageHint =>
      'நீங்கள் தேர்ந்தெடுக்கும் மொழி உங்கள் கணக்கில் சேமிக்கப்படும்.';

  @override
  String get languageSaved => 'மொழி மாற்றப்பட்டது.';

  @override
  String get helpContactTitle => 'எங்களைத் தொடர்புகொள்ளுங்கள்';

  @override
  String get helpContactPending =>
      'உதவிக்கான தொடர்பு விவரங்கள் விரைவில் சேர்க்கப்படும்.';

  @override
  String get helpPhone => 'தொலைபேசி';

  @override
  String get helpEmail => 'மின்னஞ்சல்';

  @override
  String get helpHours => 'வேலை நேரம்';

  @override
  String get comingSoonShort => 'விரைவில் வரும்';

  @override
  String get helpFaqTitle => 'பொதுவான கேள்விகள்';

  @override
  String get faqProfileQuestion => 'என் சுயவிவரத்தை எப்படி மாற்றுவது?';

  @override
  String get faqProfileAnswer =>
      'பட்டியலைத் திறந்து, என் சுயவிவரம் என்பதைத் தட்டி, விவரங்களை மாற்றிவிட்டு, சேமி என்பதைத் தட்டுங்கள்.';

  @override
  String get faqLanguageQuestion => 'மொழியை எப்படி மாற்றுவது?';

  @override
  String get faqLanguageAnswer =>
      'பட்டியலைத் திறந்து, அமைப்புகள் என்பதைத் தட்டி, பிறகு மொழி என்பதைத் தட்டி, உங்கள் மொழியைத் தேர்ந்தெடுங்கள்.';

  @override
  String get faqPhotoQuestion => 'என் சுயவிவரப் படத்தை எப்படி நீக்குவது?';

  @override
  String get faqPhotoAnswer =>
      'என் சுயவிவரம் பகுதியைத் திறந்து, படத்தை நீக்கு என்பதைத் தட்டி, பிறகு சேமி என்பதைத் தட்டுங்கள்.';

  @override
  String get faqBookingQuestion =>
      'இப்போது தொழிலாளரை முன்பதிவு செய்ய முடியுமா?';

  @override
  String get faqBookingAnswer =>
      'முன்பதிவு வசதி இன்னும் இல்லை. விரைவில் வரும்.';

  @override
  String get draftNotice =>
      'இது ஒரு வரைவு; இதில் மாற்றங்கள் வரலாம். மொழிபெயர்ப்பு ஆங்கில உரையிலிருந்து வேறுபட்டால், ஆங்கில உரையே செல்லுபடியாகும்.';

  @override
  String get aboutIntro =>
      'விவசாய மற்றும் வெளிப்புற வேலைகளுக்காக, வாடிக்கையாளர்களை உள்ளூர் கூலித் தொழிலாளர்களுடன் AgriHire இணைக்கிறது.';

  @override
  String get aboutServices =>
      'தேங்காய் பறித்தல், புல் வெட்டுதல், விவசாய வேலை, அறுவடை, களை எடுத்தல் மற்றும் நடவு ஆகிய சேவைகள் உள்ளன.';

  @override
  String get aboutStatus =>
      'இன்றே உங்கள் சுயவிவரத்தை உருவாக்கலாம். தொழிலாளர் முன்பதிவும் கட்டண வசதியும் விரைவில் வரும்.';

  @override
  String get termsUseTitle => 'AgriHire-ஐப் பயன்படுத்துதல்';

  @override
  String get termsUseBody =>
      'AgriHire-ஐப் பயன்படுத்துவதன் மூலம் இந்த விதிமுறைகளை ஒப்புக்கொள்கிறீர்கள். ஒப்புக்கொள்ளவில்லை என்றால், தயவுசெய்து இந்தச் செயலியைப் பயன்படுத்த வேண்டாம்.';

  @override
  String get termsAccountTitle => 'உங்கள் கணக்கு';

  @override
  String get termsAccountBody =>
      'உங்கள் கைபேசி எண் மற்றும் ஒருமுறை கடவுச்சொல் (OTP) மூலம் உள்நுழைகிறீர்கள். சரியான தகவல்களைக் கொடுங்கள், உங்கள் கைபேசியையும் OTP-யையும் பாதுகாப்பாக வையுங்கள், வேறு யாராவது உங்கள் கணக்கைப் பயன்படுத்தினால் எங்களுக்குத் தெரிவியுங்கள்.';

  @override
  String get termsServicesTitle => 'சேவைகள்';

  @override
  String get termsServicesBody =>
      'வாடிக்கையாளர்கள் உள்ளூர் தொழிலாளர்களைக் கண்டறிய AgriHire உதவுகிறது. முன்பதிவும் கட்டண வசதியும் இன்னும் இல்லை. அவை தொடங்கும் முன் அவற்றுக்கான விதிமுறைகள் சேர்க்கப்படும்.';

  @override
  String get termsConductTitle => 'ஏற்கத்தக்க பயன்பாடு';

  @override
  String get termsConductBody =>
      'சட்டவிரோதமான, தீங்கு விளைவிக்கும் அல்லது நேர்மையற்ற எதற்கும் AgriHire-ஐப் பயன்படுத்த வேண்டாம். பொய்யான விவரங்களைக் கொடுக்கவோ, பிறரின் தகவல்களைத் தவறாகப் பயன்படுத்தவோ வேண்டாம்.';

  @override
  String get termsSuspendTitle => 'கணக்கு நிறுத்தம்';

  @override
  String get termsSuspendBody =>
      'இந்த விதிமுறைகளை மீறும் அல்லது பிறருக்கு ஆபத்து ஏற்படுத்தும் கணக்கை நாங்கள் தற்காலிகமாக நிறுத்தலாம்.';

  @override
  String get termsChangesTitle => 'மாற்றங்களும் சட்டமும்';

  @override
  String get termsChangesBody =>
      'நாங்கள் இந்த விதிமுறைகளை மாற்றலாம்; புதிய பதிப்பைச் செயலியில் காட்டுவோம். இந்த விதிமுறைகள் இந்தியச் சட்டங்களுக்கு உட்பட்டவை.';

  @override
  String get privacyCollectTitle => 'நாங்கள் சேகரிக்கும் தகவல்கள்';

  @override
  String get privacyCollectBody =>
      'உங்கள் கைபேசி எண், பெயர், முகவரி, மாநிலம், மாவட்டம், நகரம் அல்லது கிராமம், PIN குறியீடு மற்றும் மொழித் தேர்வு. மின்னஞ்சல் முகவரியும் சுயவிவரப் படமும் விருப்பத்திற்குரியவை.';

  @override
  String get privacyUseTitle => 'அவற்றை எப்படிப் பயன்படுத்துகிறோம்';

  @override
  String get privacyUseBody =>
      'உங்களை உள்நுழையச் செய்ய, உங்கள் சுயவிவரத்தைக் காட்ட, முன்பதிவு வசதி வந்ததும் உள்ளூர் தொழிலாளர்களுடன் உங்களை இணைக்கப் பயன்படுத்துகிறோம்.';

  @override
  String get privacyShareTitle => 'பகிர்தல் மற்றும் சேவை வழங்குநர்கள்';

  @override
  String get privacyShareBody =>
      'உங்கள் தனிப்பட்ட தகவல்களை நாங்கள் விற்பதில்லை. தொலைபேசி உள்நுழைவுக்கு Google Firebase, தரவைச் சேமிக்க MongoDB, சேவையை இயக்க Render ஆகியவற்றைப் பயன்படுத்துகிறோம்.';

  @override
  String get privacyControlTitle => 'உங்கள் விருப்பங்கள்';

  @override
  String get privacyControlBody =>
      'என் சுயவிவரம் பகுதியில் உங்கள் விவரங்களை மாற்றலாம் அல்லது படத்தை நீக்கலாம். உங்கள் கணக்கு அல்லது தரவை நீக்கக் கோர, AgriHire உதவிக் குழுவைத் தொடர்புகொள்ளுங்கள்.';

  @override
  String get privacyChangesTitle => 'இந்தக் கொள்கையில் மாற்றங்கள்';

  @override
  String get privacyChangesBody =>
      'நாங்கள் இந்தக் கொள்கையை மாற்றலாம்; புதிய பதிப்பைச் செயலியில் காட்டுவோம்.';

  @override
  String stateName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      's1': 'ஜம்மு மற்றும் காஷ்மீர்',
      's2': 'இமாச்சலப் பிரதேசம்',
      's3': 'பஞ்சாப்',
      's4': 'சண்டிகர்',
      's5': 'உத்தராகண்ட்',
      's6': 'ஹரியானா',
      's7': 'டெல்லி',
      's8': 'ராஜஸ்தான்',
      's9': 'உத்தரப் பிரதேசம்',
      's10': 'பீகார்',
      's11': 'சிக்கிம்',
      's12': 'அருணாச்சலப் பிரதேசம்',
      's13': 'நாகாலாந்து',
      's14': 'மணிப்பூர்',
      's15': 'மிசோரம்',
      's16': 'திரிபுரா',
      's17': 'மேகாலயா',
      's18': 'அசாம்',
      's19': 'மேற்கு வங்காளம்',
      's20': 'ஜார்கண்ட்',
      's21': 'ஒடிசா',
      's22': 'சத்தீஸ்கர்',
      's23': 'மத்தியப் பிரதேசம்',
      's24': 'குஜராத்',
      's27': 'மகாராஷ்டிரா',
      's28': 'ஆந்திரப் பிரதேசம்',
      's29': 'கர்நாடகா',
      's30': 'கோவா',
      's31': 'இலட்சத்தீவுகள்',
      's32': 'கேரளா',
      's33': 'தமிழ்நாடு',
      's34': 'புதுச்சேரி',
      's35': 'அந்தமான் நிக்கோபார் தீவுகள்',
      's36': 'தெலங்காணா',
      's37': 'லடாக்',
      's38': 'தாத்ரா மற்றும் நகர் ஹவேலி மற்றும் தாமன் மற்றும் தியூ',
      'other': '',
    });
    return '$_temp0';
  }
}
