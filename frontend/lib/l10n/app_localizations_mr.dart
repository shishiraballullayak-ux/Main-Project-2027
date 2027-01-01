// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get menuMyProfile => 'माझी प्रोफाइल';

  @override
  String get menuBookWorker => 'कामगार बुक करा';

  @override
  String get menuMyBooking => 'माझे बुकिंग';

  @override
  String get menuBookingHistory => 'आधीची बुकिंग';

  @override
  String get menuPayments => 'पेमेंट आणि व्यवहार';

  @override
  String get menuSettings => 'सेटिंग्ज';

  @override
  String get menuLogout => 'लॉग आउट';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsHelp => 'मदत आणि सहाय्य';

  @override
  String get settingsTerms => 'अटी आणि शर्ती';

  @override
  String get settingsPrivacy => 'गोपनीयता धोरण';

  @override
  String get settingsAbout => 'AgriHire बद्दल';

  @override
  String get comingSoon => 'ही सुविधा लवकरच येत आहे.';

  @override
  String get openMenu => 'मेनू उघडा';

  @override
  String get customerProfileTooltip => 'ग्राहक प्रोफाइल';

  @override
  String get hello => 'नमस्कार';

  @override
  String helloName(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get homeQuestion => 'आज तुम्हाला कोणत्या कामात मदत हवी आहे?';

  @override
  String get yourAccount => 'तुमचे AGRIHIRE खाते';

  @override
  String get exploreServices => 'सेवा पाहा';

  @override
  String get serviceCoconut => 'नारळ काढणे';

  @override
  String get serviceGrass => 'गवत कापणे';

  @override
  String get serviceFarming => 'शेतीकाम';

  @override
  String get serviceHarvesting => 'पीक काढणी';

  @override
  String get serviceWeeding => 'खुरपणी आणि लावणी';

  @override
  String get serviceOther => 'इतर सेवा';

  @override
  String get homeTagline =>
      'तुमचे शेत, तुमच्या सोयीने. गरज असेल तेव्हा विश्वासू स्थानिक मदत मिळवा.';

  @override
  String get welcome => 'AgriHire मध्ये आपले स्वागत आहे';

  @override
  String welcomeName(String name) {
    return '$name, AgriHire मध्ये आपले स्वागत आहे';
  }

  @override
  String get setupIntro =>
      'चला, तुमची ग्राहक प्रोफाइल तयार करूया, म्हणजे स्थानिक कामगार तुमच्याशी संपर्क करू शकतील.';

  @override
  String get getStarted => 'सुरू करा';

  @override
  String get myProfileTitle => 'माझी प्रोफाइल';

  @override
  String get personalDetails => 'वैयक्तिक माहिती';

  @override
  String get accountNumberLabel => 'AGRIHIRE खाते क्रमांक';

  @override
  String get editHint =>
      'ही तुमची सेव्ह केलेली माहिती आहे. कोणतीही माहिती बदला आणि सेव्ह करा वर टॅप करा.';

  @override
  String get setupHint =>
      'तुमचे ग्राहक खाते पूर्ण करण्यासाठी संपर्क आणि पत्त्याची माहिती भरा.';

  @override
  String get choosePhoto => 'प्रोफाइल फोटो निवडा';

  @override
  String get photoOptional => 'प्रोफाइल फोटो (ऐच्छिक)';

  @override
  String get removePhoto => 'फोटो काढून टाका';

  @override
  String get photoWillBeDeleted =>
      'तुम्ही सेव्ह करा वर टॅप केल्यावर तुमचा फोटो हटवला जाईल.';

  @override
  String get fullName => 'पूर्ण नाव';

  @override
  String get nameField => 'नाव';

  @override
  String get emailOptional => 'ईमेल पत्ता (ऐच्छिक)';

  @override
  String get verifiedMobile => 'पडताळलेला मोबाइल नंबर';

  @override
  String get verifiedUnavailable => 'पडताळलेला नंबर उपलब्ध नाही';

  @override
  String get stateLabel => 'राज्य / केंद्रशासित प्रदेश';

  @override
  String get stateField => 'राज्य';

  @override
  String get districtLabel => 'जिल्हा';

  @override
  String get localityLabel => 'शहर / नगर / गाव';

  @override
  String get locationSource =>
      'ठिकाणांची यादी: भारत सरकारची लोकल गव्हर्नमेंट डिरेक्टरी (LGD), Jal Jeevan Mission आणि GeoNames (CC BY 4.0).';

  @override
  String get addressLabel => 'पत्ता (अचूक ठिकाण)';

  @override
  String get addressField => 'पत्ता';

  @override
  String get pinCode => 'PIN कोड';

  @override
  String get save => 'सेव्ह करा';

  @override
  String get saveAndContinue => 'सेव्ह करून पुढे जा';

  @override
  String get profileSaved => 'प्रोफाइल सेव्ह झाली.';

  @override
  String requiredField(String field) {
    return '$field आवश्यक आहे.';
  }

  @override
  String maxLengthField(String field, int max) {
    return '$field: जास्तीत जास्त $max अक्षरे चालतील.';
  }

  @override
  String get invalidEmail => 'योग्य ईमेल पत्ता लिहा.';

  @override
  String get invalidPin => 'PIN कोडमध्ये बरोबर 6 अंक असावेत.';

  @override
  String get completeRequired => 'पुढे जाण्यापूर्वी सर्व आवश्यक माहिती भरा.';

  @override
  String get photoTypeError => 'JPG, PNG किंवा WebP फोटो निवडा.';

  @override
  String get photoTooLarge => 'हा फोटो खूप मोठा आहे. लहान फोटो निवडा.';

  @override
  String get photoAccessUnavailable =>
      'फोटो उघडण्याची परवानगी उपलब्ध नाही. तुम्ही फोटोशिवाय पुढे जाऊ शकता.';

  @override
  String get signInRefreshFailed =>
      'तुमचे साइन-इन रिफ्रेश होऊ शकले नाही. इंटरनेट कनेक्शन तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get locationLoadError =>
      'ठिकाणांची माहिती लोड होऊ शकली नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get selectState => 'राज्य किंवा केंद्रशासित प्रदेश निवडा';

  @override
  String get selectDistrict => 'जिल्हा निवडा';

  @override
  String get selectLocality => 'शहर, नगर किंवा गाव निवडा';

  @override
  String get search => 'शोधा';

  @override
  String useTyped(String value) {
    return '\"$value\" वापरा';
  }

  @override
  String get notInList => 'यादीत नाही? स्वतः लिहा.';

  @override
  String get noMatches => 'काहीही सापडले नाही.';

  @override
  String get cityTown => 'शहर / नगर';

  @override
  String get villagePanchayat => 'गाव / पंचायत';

  @override
  String get hamletLocality => 'वाडी / वस्ती';

  @override
  String get errorNetwork =>
      'AgriHire शी संपर्क होऊ शकला नाही. इंटरनेट कनेक्शन तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get errorTimeout =>
      'सर्व्हर उत्तर द्यायला खूप वेळ घेत आहे. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get errorInvalidResponse =>
      'AgriHire कडून योग्य उत्तर मिळाले नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get errorSessionExpired =>
      'तुमचे साइन-इन संपले आहे. कृपया पुन्हा साइन-इन करा.';

  @override
  String get errorSuspended => 'हे ग्राहक खाते निलंबित केले आहे.';

  @override
  String get errorStateUnavailable => 'AgriHire अजून या राज्यात उपलब्ध नाही.';

  @override
  String get accountOnHold =>
      'तुमचे खाते होल्डवर आहे. तुम्ही पाहू शकता, पण बदल करू शकत नाही. AgriHire सपोर्टशी संपर्क साधा.';

  @override
  String get errorInvalidDetails =>
      'काही माहिती योग्य नाही. ती तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get errorGeneric => 'काहीतरी चूक झाली. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get languageHint => 'तुम्ही निवडलेली भाषा तुमच्या खात्यात सेव्ह होते.';

  @override
  String get languageSaved => 'भाषा बदलली आहे.';

  @override
  String get helpContactTitle => 'आमच्याशी संपर्क साधा';

  @override
  String get helpContactPending => 'मदतीसाठी संपर्क माहिती लवकरच दिली जाईल.';

  @override
  String get helpPhone => 'फोन';

  @override
  String get helpEmail => 'ईमेल';

  @override
  String get helpHours => 'कामाची वेळ';

  @override
  String get comingSoonShort => 'लवकरच येत आहे';

  @override
  String get helpFaqTitle => 'नेहमीचे प्रश्न';

  @override
  String get faqProfileQuestion => 'मी माझी प्रोफाइल कशी बदलू?';

  @override
  String get faqProfileAnswer =>
      'मेनू उघडा, माझी प्रोफाइल वर टॅप करा, तुमची माहिती बदला आणि सेव्ह करा वर टॅप करा.';

  @override
  String get faqLanguageQuestion => 'मी भाषा कशी बदलू?';

  @override
  String get faqLanguageAnswer =>
      'मेनू उघडा, सेटिंग्ज वर टॅप करा, मग भाषा वर टॅप करा आणि तुमची भाषा निवडा.';

  @override
  String get faqPhotoQuestion => 'मी माझा प्रोफाइल फोटो कसा हटवू?';

  @override
  String get faqPhotoAnswer =>
      'माझी प्रोफाइल उघडा, फोटो काढून टाका वर टॅप करा, मग सेव्ह करा वर टॅप करा.';

  @override
  String get faqBookingQuestion => 'मी आता कामगार बुक करू शकतो का?';

  @override
  String get faqBookingAnswer => 'बुकिंग अजून उपलब्ध नाही. ते लवकरच येत आहे.';

  @override
  String get draftNotice =>
      'हा मसुदा आहे आणि त्यात बदल होऊ शकतो. भाषांतर आणि इंग्रजी मजकूर यात फरक असल्यास इंग्रजी मजकूर ग्राह्य धरला जाईल.';

  @override
  String get aboutIntro =>
      'AgriHire शेती आणि बाहेरच्या कामांसाठी ग्राहकांना स्थानिक रोजंदारी कामगारांशी जोडते.';

  @override
  String get aboutServices =>
      'सेवांमध्ये नारळ काढणे, गवत कापणे, शेतीकाम, पीक काढणी, खुरपणी आणि लावणी यांचा समावेश आहे.';

  @override
  String get aboutStatus =>
      'तुम्ही आजच तुमची प्रोफाइल तयार करू शकता. कामगार बुकिंग आणि पेमेंट लवकरच येत आहे.';

  @override
  String get termsUseTitle => 'AgriHire चा वापर';

  @override
  String get termsUseBody =>
      'AgriHire वापरून तुम्ही या अटी मान्य करता. तुम्हाला मान्य नसल्यास कृपया ॲप वापरू नका.';

  @override
  String get termsAccountTitle => 'तुमचे खाते';

  @override
  String get termsAccountBody =>
      'तुम्ही तुमचा मोबाइल नंबर आणि एकदाच वापरायचा पासवर्ड (OTP) वापरून साइन-इन करता. खरी माहिती द्या, तुमचा फोन आणि OTP सुरक्षित ठेवा आणि दुसरे कोणी तुमचे खाते वापरत असल्यास आम्हाला कळवा.';

  @override
  String get termsServicesTitle => 'सेवा';

  @override
  String get termsServicesBody =>
      'AgriHire ग्राहकांना स्थानिक कामगार शोधायला मदत करते. बुकिंग आणि पेमेंट अजून उपलब्ध नाहीत. ते सुरू होण्यापूर्वी त्यांच्या अटी जोडल्या जातील.';

  @override
  String get termsConductTitle => 'योग्य वापर';

  @override
  String get termsConductBody =>
      'कोणत्याही बेकायदेशीर, हानिकारक किंवा अप्रामाणिक कामासाठी AgriHire वापरू नका. खोटी माहिती देऊ नका आणि दुसऱ्याच्या माहितीचा गैरवापर करू नका.';

  @override
  String get termsSuspendTitle => 'खाते निलंबन';

  @override
  String get termsSuspendBody =>
      'या अटी मोडणारे किंवा इतरांना धोका निर्माण करणारे खाते आम्ही निलंबित करू शकतो.';

  @override
  String get termsChangesTitle => 'बदल आणि कायदा';

  @override
  String get termsChangesBody =>
      'आम्ही या अटींमध्ये बदल करू शकतो आणि नवीन आवृत्ती ॲपमध्ये दाखवू. या अटींना भारताचे कायदे लागू आहेत.';

  @override
  String get privacyCollectTitle => 'आम्ही कोणती माहिती घेतो';

  @override
  String get privacyCollectBody =>
      'तुमचा मोबाइल नंबर, नाव, पत्ता, राज्य, जिल्हा, शहर किंवा गाव, PIN कोड आणि भाषेची निवड. ईमेल पत्ता आणि प्रोफाइल फोटो देणे ऐच्छिक आहे.';

  @override
  String get privacyUseTitle => 'आम्ही ती कशी वापरतो';

  @override
  String get privacyUseBody =>
      'तुम्हाला साइन-इन करण्यासाठी, तुमची प्रोफाइल दाखवण्यासाठी आणि बुकिंग सुरू झाल्यावर तुम्हाला स्थानिक कामगारांशी जोडण्यासाठी.';

  @override
  String get privacyShareTitle => 'माहिती शेअर करणे आणि सेवा पुरवठादार';

  @override
  String get privacyShareBody =>
      'आम्ही तुमची वैयक्तिक माहिती विकत नाही. आम्ही फोन साइन-इनसाठी Google Firebase, माहिती साठवण्यासाठी MongoDB आणि सेवा चालवण्यासाठी Render वापरतो.';

  @override
  String get privacyControlTitle => 'तुमचे पर्याय';

  @override
  String get privacyControlBody =>
      'तुम्ही माझी प्रोफाइल मध्ये तुमची माहिती बदलू शकता किंवा तुमचा फोटो हटवू शकता. तुमचे खाते किंवा माहिती हटवण्याची विनंती करण्यासाठी AgriHire सहाय्य टीमशी संपर्क साधा.';

  @override
  String get privacyChangesTitle => 'या धोरणातील बदल';

  @override
  String get privacyChangesBody =>
      'आम्ही या धोरणात बदल करू शकतो आणि नवीन आवृत्ती ॲपमध्ये दाखवू.';

  @override
  String stateName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      's1': 'जम्मू आणि काश्मीर',
      's2': 'हिमाचल प्रदेश',
      's3': 'पंजाब',
      's4': 'चंदीगड',
      's5': 'उत्तराखंड',
      's6': 'हरियाणा',
      's7': 'दिल्ली',
      's8': 'राजस्थान',
      's9': 'उत्तर प्रदेश',
      's10': 'बिहार',
      's11': 'सिक्कीम',
      's12': 'अरुणाचल प्रदेश',
      's13': 'नागालँड',
      's14': 'मणिपूर',
      's15': 'मिझोरम',
      's16': 'त्रिपुरा',
      's17': 'मेघालय',
      's18': 'आसाम',
      's19': 'पश्चिम बंगाल',
      's20': 'झारखंड',
      's21': 'ओडिशा',
      's22': 'छत्तीसगड',
      's23': 'मध्य प्रदेश',
      's24': 'गुजरात',
      's27': 'महाराष्ट्र',
      's28': 'आंध्र प्रदेश',
      's29': 'कर्नाटक',
      's30': 'गोवा',
      's31': 'लक्षद्वीप',
      's32': 'केरळ',
      's33': 'तामिळनाडू',
      's34': 'पुदुच्चेरी',
      's35': 'अंदमान आणि निकोबार बेटे',
      's36': 'तेलंगणा',
      's37': 'लडाख',
      's38': 'दादरा आणि नगर हवेली आणि दमण आणि दीव',
      'other': '',
    });
    return '$_temp0';
  }
}
